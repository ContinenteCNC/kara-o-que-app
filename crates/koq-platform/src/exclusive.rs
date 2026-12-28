//! WASAPI em modo exclusivo, por eventos: o programa entrega cada bloco direto ao driver.

use crate::direct::{
    Alive, Direct, DirectError, Duplex, Ending, HUSH, Make, clock_ns, wait_closed,
};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::sync::{Arc, mpsc};
use std::thread::JoinHandle;
use windows::Win32::Devices::FunctionDiscovery::PKEY_Device_FriendlyName;
use windows::Win32::Foundation::{CloseHandle, HANDLE, WAIT_OBJECT_0, WAIT_TIMEOUT};
use windows::Win32::Media::Audio::{
    AUDCLNT_BUFFERFLAGS_DATA_DISCONTINUITY, AUDCLNT_BUFFERFLAGS_SILENT,
    AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED, AUDCLNT_E_DEVICE_INVALIDATED, AUDCLNT_SHAREMODE_EXCLUSIVE,
    AUDCLNT_STREAMFLAGS_EVENTCALLBACK, DEVICE_STATE_ACTIVE, EDataFlow, IAudioCaptureClient,
    IAudioClient, IAudioRenderClient, IMMDevice, IMMDeviceEnumerator, MMDeviceEnumerator,
    WAVEFORMATEX, WAVEFORMATEXTENSIBLE, WAVEFORMATEXTENSIBLE_0, eCapture, eConsole, eRender,
};
use windows::Win32::Media::KernelStreaming::WAVE_FORMAT_EXTENSIBLE;
use windows::Win32::System::Com::{
    CLSCTX_ALL, COINIT_MULTITHREADED, CoCreateInstance, CoInitializeEx, STGM_READ,
};
use windows::Win32::System::Threading::{
    CreateEventW, WaitForMultipleObjects, WaitForSingleObject,
};
use windows::core::{Error, GUID, Result as WinResult};

const PCM: GUID = GUID::from_u128(0x00000001_0000_0010_8000_00aa00389b71);
const FLOAT: GUID = GUID::from_u128(0x00000003_0000_0010_8000_00aa00389b71);
/// Avisos do Windows: sem nenhum por este tempo, duas vezes seguidas, o dispositivo parou.
const SILENCE_MS: u32 = 500;
/// Máximo de espera pelo fim sem barulho.
const ENDING_NS: u64 = 300_000_000;

/// Formato das amostras do dispositivo.
#[derive(Clone, Copy, Debug, PartialEq)]
struct Format {
    bits: u16,
    valid: u16,
    channels: u16,
    float: bool,
    rate: u32,
}

/// (bits, bits que valem, ponto flutuante), do melhor ao mais simples.
const SAMPLES: [(u16, u16, bool); 5] = [
    (24, 24, false),
    (32, 24, false),
    (32, 32, false),
    (16, 16, false),
    (32, 32, true),
];

impl Format {
    fn wave(self) -> WAVEFORMATEXTENSIBLE {
        let align = self.channels * self.bits / 8;
        WAVEFORMATEXTENSIBLE {
            Format: WAVEFORMATEX {
                wFormatTag: WAVE_FORMAT_EXTENSIBLE as u16,
                nChannels: self.channels,
                nSamplesPerSec: self.rate,
                nAvgBytesPerSec: self.rate * u32::from(align),
                nBlockAlign: align,
                wBitsPerSample: self.bits,
                cbSize: 22,
            },
            Samples: WAVEFORMATEXTENSIBLE_0 {
                wValidBitsPerSample: self.valid,
            },
            dwChannelMask: if self.channels == 1 { 4 } else { 3 },
            SubFormat: if self.float { FLOAT } else { PCM },
        }
    }

    fn bytes(self) -> usize {
        usize::from(self.bits / 8)
    }

    fn read(self, b: &[u8]) -> f32 {
        match *b {
            [a, b, c, d] if self.float => f32::from_le_bytes([a, b, c, d]),
            [a, b] => f32::from(i16::from_le_bytes([a, b])) / 32_768.0,
            [a, b, c] => (i32::from_le_bytes([0, a, b, c]) >> 8) as f32 / 8_388_608.0,
            [a, b, c, d] => i32::from_le_bytes([a, b, c, d]) as f32 / 2_147_483_648.0,
            _ => 0.0,
        }
    }

    fn write(self, b: &mut [u8], v: f32) {
        let v = v.clamp(-1.0, 1.0);
        match (self.float, self.bits) {
            (true, _) => b.copy_from_slice(&v.to_le_bytes()),
            (_, 16) => b.copy_from_slice(&((v * 32_767.0) as i16).to_le_bytes()),
            (_, 24) => {
                b.copy_from_slice(&((v * 8_388_607.0) as i32).to_le_bytes()[..3]);
            }
            _ => b.copy_from_slice(&((f64::from(v) * 2_147_483_647.0) as i32).to_le_bytes()),
        }
    }
}

struct Event(HANDLE);

impl Drop for Event {
    fn drop(&mut self) {
        // SAFETY: o evento é nosso e ninguém mais o usa.
        let _ = unsafe { CloseHandle(self.0) };
    }
}

fn refused(what: &str, e: &Error) -> DirectError {
    DirectError::Refused(format!("{what}: {} ({:#010x})", e.message(), e.code().0))
}

/// O dispositivo ligado com `part` no nome (`None` = o padrão), e o nome dele.
fn find(flow: EDataFlow, part: Option<&str>) -> WinResult<Option<(IMMDevice, String)>> {
    // SAFETY: interfaces válidas, usadas só nesta thread, que já iniciou o COM.
    unsafe {
        let all: IMMDeviceEnumerator = CoCreateInstance(&MMDeviceEnumerator, None, CLSCTX_ALL)?;
        let name = |d: &IMMDevice| -> WinResult<String> {
            let v = d
                .OpenPropertyStore(STGM_READ)?
                .GetValue(&PKEY_Device_FriendlyName)?;
            Ok(v.to_string())
        };
        let Some(part) = part else {
            let Ok(d) = all.GetDefaultAudioEndpoint(flow, eConsole) else {
                return Ok(None);
            };
            let n = name(&d)?;
            return Ok(Some((d, n)));
        };
        let part = part.to_lowercase();
        let list = all.EnumAudioEndpoints(flow, DEVICE_STATE_ACTIVE)?;
        for i in 0..list.GetCount()? {
            let d = list.Item(i)?;
            let n = name(&d)?;
            if n.to_lowercase().contains(&part) {
                return Ok(Some((d, n)));
            }
        }
        Ok(None)
    }
}

struct Side {
    client: IAudioClient,
    format: Format,
    frames: u32,
    event: Event,
}

fn activate(d: &IMMDevice) -> WinResult<IAudioClient> {
    // SAFETY: interface válida.
    unsafe { d.Activate(CLSCTX_ALL, None) }
}

fn format(d: &IMMDevice, rate: u32) -> WinResult<Option<Format>> {
    let client = activate(d)?;
    for channels in [2, 1] {
        for (bits, valid, float) in SAMPLES {
            let f = Format {
                bits,
                valid,
                channels,
                float,
                rate,
            };
            let wave = f.wave();
            // SAFETY: `wave` vive até o fim da chamada.
            let ok = unsafe {
                client.IsFormatSupported(AUDCLNT_SHAREMODE_EXCLUSIVE, &raw const wave.Format, None)
            };
            if ok.is_ok() {
                return Ok(Some(f));
            }
        }
    }
    Ok(None)
}

fn open(d: &IMMDevice, format: Format, ms: f64) -> WinResult<Side> {
    let wave = format.wave();
    // SAFETY: interfaces e ponteiros válidos durante as chamadas.
    unsafe {
        let init = |c: &IAudioClient, period: i64| {
            c.Initialize(
                AUDCLNT_SHAREMODE_EXCLUSIVE,
                AUDCLNT_STREAMFLAGS_EVENTCALLBACK,
                period,
                period,
                &raw const wave.Format,
                None,
            )
        };
        let mut client = activate(d)?;
        let mut least = 0i64;
        client.GetDevicePeriod(None, Some(&mut least))?;
        let period = ((ms * 10_000.0) as i64).max(least);
        match init(&client, period) {
            // O driver só aceita blocos de um múltiplo dele: o Windows diz qual, e abre-se de novo.
            Err(e) if e.code() == AUDCLNT_E_BUFFER_SIZE_NOT_ALIGNED => {
                let frames = f64::from(client.GetBufferSize()?);
                client = activate(d)?;
                init(
                    &client,
                    (1e7 * frames / f64::from(format.rate)).round() as i64,
                )?;
            }
            r => r?,
        }
        let event = Event(CreateEventW(None, false, false, None)?);
        client.SetEventHandle(event.0)?;
        let frames = client.GetBufferSize()?;
        Ok(Side {
            client,
            format,
            frames,
            event,
        })
    }
}

struct Running {
    stop: Arc<AtomicBool>,
    thread: Option<JoinHandle<()>>,
}

impl Drop for Running {
    fn drop(&mut self) {
        self.stop.store(true, Relaxed);
        if let Some(t) = self.thread.take() {
            let _ = t.join();
        }
    }
}

type Ready = (u32, u32, String, String);

/// `input` e `output`: parte do nome; `None` = o padrão do Windows. `ms`: tamanho do bloco, nunca menor que o
/// mínimo do driver.
pub fn open_exclusive(
    input: Option<&str>,
    output: Option<&str>,
    ms: f64,
    make: Make,
) -> Result<Direct, DirectError> {
    wait_closed();
    let (input, output) = (input.map(String::from), output.map(String::from));
    let (broken, stop) = (
        Arc::new(AtomicBool::new(false)),
        Arc::new(AtomicBool::new(false)),
    );
    let (ready, opened) = mpsc::channel::<Result<Ready, DirectError>>();
    let (lost, ended) = (broken.clone(), stop.clone());
    let thread = std::thread::spawn(move || {
        // SAFETY: esta thread é só nossa.
        let _ = unsafe { CoInitializeEx(None, COINIT_MULTITHREADED) };
        let (cap, ren, names) = match pair(input.as_deref(), output.as_deref(), ms) {
            Ok(p) => p,
            Err(e) => return drop(ready.send(Err(e))),
        };
        let rate = cap.format.rate;
        let mut path = make(rate);
        let begun = |r: &mpsc::Sender<_>| {
            let _ = r.send(Ok((rate, ren.frames, names.0.clone(), names.1.clone())));
        };
        crate::promote_audio_thread();
        let r = pump(&cap, &ren, &mut *path, &ended, &|| begun(&ready));
        // A saída primeiro: enquanto o microfone para, ela repetiria os últimos blocos.
        // SAFETY: interfaces válidas; parar o que já parou só devolve um código.
        unsafe {
            let _ = ren.client.Stop();
            let _ = cap.client.Stop();
        }
        if let Err(e) = r {
            lost.store(true, Relaxed);
            // Se já tinha começado, ninguém mais escuta aqui.
            let _ = ready.send(Err(refused("som exclusivo", &e)));
        }
    });
    let running = Running {
        stop,
        thread: Some(thread),
    };
    let (rate, frames, in_name, out_name) = opened
        .recv()
        .unwrap_or_else(|_| Err(DirectError::Refused("a thread do áudio parou".into())))?;
    Ok(Direct {
        rate,
        frames,
        in_name,
        out_name,
        broken,
        _keep: Box::new(running),
        _alive: Alive::new(),
    })
}

fn pair(
    input: Option<&str>,
    output: Option<&str>,
    ms: f64,
) -> Result<(Side, Side, (String, String)), DirectError> {
    let (mic, mic_name) = find(eCapture, input)
        .map_err(|e| refused("microfone", &e))?
        .ok_or(DirectError::NoInput)?;
    let (out, out_name) = find(eRender, output)
        .map_err(|e| refused("saída", &e))?
        .ok_or(DirectError::NoOutput)?;
    // As duas pontas na mesma taxa: assim nada precisa ser convertido.
    for rate in [48_000, 44_100] {
        let a = format(&mic, rate).map_err(|e| refused("microfone", &e))?;
        let b = format(&out, rate).map_err(|e| refused("saída", &e))?;
        if let (Some(a), Some(b)) = (a, b) {
            let cap = open(&mic, a, ms).map_err(|e| refused("microfone", &e))?;
            let ren = open(&out, b, ms).map_err(|e| refused("saída", &e))?;
            return Ok((cap, ren, (mic_name, out_name)));
        }
    }
    Err(DirectError::Refused(
        "o microfone e a saída não têm um formato em comum no modo exclusivo".into(),
    ))
}

fn ns(frames: u32, rate: u32) -> u64 {
    u64::from(frames) * 1_000_000_000 / u64::from(rate)
}

fn pump(
    cap: &Side,
    ren: &Side,
    path: &mut dyn Duplex,
    stop: &AtomicBool,
    begun: &dyn Fn(),
) -> WinResult<()> {
    let rate = cap.format.rate;
    let mut voice = vec![0.0f32; 2 * cap.frames as usize];
    let mut sound = vec![0.0f32; 2 * ren.frames as usize];
    let (in_ns, out_ns) = (ns(cap.frames, rate), ns(ren.frames, rate));
    let bytes = ren.frames as usize * usize::from(ren.format.channels) * ren.format.bytes();
    let events = [cap.event.0, ren.event.0];
    let (mut read_at, mut wrote_at, mut quiet) = (0u64, 0u64, 0u32);
    let mut ending: Option<(Ending, u64)> = None;
    // O microfone parou: a saída ainda termina em silêncio antes de avisar.
    let mut deaf: Option<Error> = None;
    // SAFETY: interfaces válidas, usadas só nesta thread; os ponteiros que o Windows dá valem até o Release
    // correspondente e têm `frames` amostras no formato aberto.
    unsafe {
        let capture: IAudioCaptureClient = cap.client.GetService()?;
        let render: IAudioRenderClient = ren.client.GetService()?;
        // O Windows exige o primeiro bloco antes de começar.
        render.GetBuffer(ren.frames)?;
        render.ReleaseBuffer(ren.frames, AUDCLNT_BUFFERFLAGS_SILENT.0 as u32)?;
        cap.client.Start()?;
        ren.client.Start()?;
        begun();
        loop {
            if ending.is_none() && (deaf.is_some() || stop.load(Relaxed) || HUSH.load(Relaxed)) {
                ending = Some((Ending::new(rate), clock_ns()));
            }
            if let Some((end, since)) = &ending
                && (end.done() || clock_ns() - since > ENDING_NS)
            {
                break;
            }
            // Só com a saída na espera qualquer aviso é dela.
            let only_out = deaf.is_some();
            let waited = if only_out { &events[1..] } else { &events };
            let woke = WaitForMultipleObjects(waited, false, SILENCE_MS);
            if woke == WAIT_TIMEOUT {
                quiet += 1;
                if quiet >= 2 {
                    return Err(AUDCLNT_E_DEVICE_INVALIDATED.into());
                }
                continue;
            }
            quiet = 0;
            // O microfone sempre antes da saída: a voz que acabou de chegar já pode sair.
            let now = clock_ns();
            let late = read_at > 0 && now - read_at > in_ns * 3 / 2;
            // Um bloco por aviso. Só depois de um atraso pode haver mais um esperando.
            let mut heard = || -> WinResult<()> {
                for _ in 0..if late { 3 } else { 1 } {
                    if capture.GetNextPacketSize()? == 0 {
                        break;
                    }
                    let (mut data, mut frames, mut flags) = (std::ptr::null_mut(), 0u32, 0u32);
                    capture.GetBuffer(&mut data, &mut frames, &mut flags, None, None)?;
                    if frames == 0 {
                        break;
                    }
                    let channels = usize::from(cap.format.channels);
                    let wide = cap.format.bytes();
                    let n = (frames as usize).min(voice.len() / 2);
                    if flags & AUDCLNT_BUFFERFLAGS_SILENT.0 as u32 != 0 {
                        voice[..2 * n].fill(0.0);
                    } else {
                        let raw = std::slice::from_raw_parts(data, n * channels * wide);
                        for (o, f) in voice
                            .as_chunks_mut::<2>()
                            .0
                            .iter_mut()
                            .zip(raw.chunks_exact(channels * wide))
                        {
                            *o = [
                                cap.format.read(&f[..wide]),
                                cap.format.read(&f[(channels - 1) * wide..][..wide]),
                            ];
                        }
                    }
                    capture.ReleaseBuffer(frames)?;
                    if read_at > 0 && flags & AUDCLNT_BUFFERFLAGS_DATA_DISCONTINUITY.0 as u32 != 0 {
                        path.lost(true);
                    }
                    read_at = clock_ns();
                    path.input(&voice[..2 * n], read_at.saturating_sub(in_ns));
                }
                Ok(())
            };
            if deaf.is_none() {
                deaf = heard().err();
            }
            let due = only_out
                || woke.0 == WAIT_OBJECT_0.0 + 1
                || WaitForSingleObject(ren.event.0, 0) == WAIT_OBJECT_0;
            if !due {
                continue;
            }
            let now = clock_ns();
            // São dois blocos em rodízio: dois períodos sem escrever = um repetido ou mudo.
            if wrote_at > 0 && now - wrote_at >= 2 * out_ns {
                path.lost(false);
            }
            wrote_at = now;
            // O bloco escrito agora toca quando acabar o que está tocando.
            path.output(&mut sound, now + out_ns);
            if let Some((end, _)) = &mut ending {
                end.apply(&mut sound);
            }
            let data = render.GetBuffer(ren.frames)?;
            let raw = std::slice::from_raw_parts_mut(data, bytes);
            let (channels, wide) = (usize::from(ren.format.channels), ren.format.bytes());
            for (f, s) in raw
                .chunks_exact_mut(channels * wide)
                .zip(sound.as_chunks::<2>().0)
            {
                if channels == 1 {
                    ren.format.write(f, 0.5 * (s[0] + s[1]));
                } else {
                    ren.format.write(&mut f[..wide], s[0]);
                    ren.format.write(&mut f[wide..][..wide], s[1]);
                }
            }
            render.ReleaseBuffer(ren.frames, 0)?;
        }
    }
    deaf.map_or(Ok(()), Err)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn samples_survive_every_format() {
        for (bits, valid, float) in SAMPLES {
            let f = Format {
                bits,
                valid,
                channels: 2,
                float,
                rate: 48_000,
            };
            for v in [-1.0f32, -0.5, 0.0, 0.25, 0.999] {
                let mut b = vec![0u8; f.bytes()];
                f.write(&mut b, v);
                assert!((f.read(&b) - v).abs() < 1e-4, "{f:?} {v}");
            }
        }
    }
}
