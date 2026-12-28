//! Som sem passar pelo misturador do Windows: modo exclusivo do WASAPI ou um driver ASIO. O microfone e a saída
//! andam em blocos curtos e iguais, na mesma thread, e é isso que diminui o atraso do retorno.

use std::sync::Arc;
use std::sync::atomic::{AtomicBool, AtomicU32, Ordering::Relaxed, Ordering::SeqCst};
use std::time::{Duration, Instant};

/// Quem recebe a voz e produz o som. Chamado na thread de áudio: sem alocar, sem trava, sem arquivo.
pub trait Duplex: Send {
    /// Amostras do microfone (estéreo intercalado) e o instante da primeira, no relógio de [`clock_ns`].
    fn input(&mut self, stereo: &[f32], capture_ns: u64);
    /// Preenche a saída (estéreo intercalado); `playback_ns` é quando a primeira amostra toca.
    fn output(&mut self, stereo: &mut [f32], playback_ns: u64);
    /// O sistema perdeu um bloco do microfone (`true`) ou da saída.
    fn lost(&mut self, microphone: bool);
}

/// Monta quem processa o som depois que a taxa é conhecida.
pub type Make = Box<dyn FnOnce(u32) -> Box<dyn Duplex> + Send>;

#[derive(Debug)]
pub enum DirectError {
    NoInput,
    NoOutput,
    /// Não há driver ASIO (com esse nome).
    NoDriver,
    /// O dispositivo ou o driver recusou; o texto é para o diagnóstico.
    Refused(String),
}

/// O que ficou aberto. Fecha ao ser solto.
pub struct Direct {
    pub rate: u32,
    /// Amostras por bloco.
    pub frames: u32,
    pub in_name: String,
    pub out_name: String,
    pub(crate) broken: Arc<AtomicBool>,
    pub(crate) _keep: Box<dyn Send>,
    /// Por último: só conta como fechado depois que `_keep` largou os dispositivos.
    pub(crate) _alive: Alive,
}

/// Fim sem barulho. A placa repete os últimos blocos até ser parada de verdade: parar com som neles vira um zumbido.
/// Por isso o som baixa a zero e só se para depois de a placa ter recebido silêncio.
#[cfg_attr(not(windows), allow(dead_code))]
pub(crate) struct Ending {
    gain: f32,
    step: f32,
    /// Blocos e amostras de silêncio já entregues.
    silent: (u32, u32),
    enough: u32,
}

#[cfg_attr(not(windows), allow(dead_code))]
impl Ending {
    const FADE_S: f32 = 0.015;
    const BLOCKS: u32 = 3;

    pub(crate) fn new(rate: u32) -> Self {
        Self {
            gain: 1.0,
            step: 1.0 / (Self::FADE_S * rate as f32),
            silent: (0, 0),
            enough: rate / 50,
        }
    }

    /// Passa por aqui cada bloco (estéreo intercalado) antes de ir para a placa.
    pub(crate) fn apply(&mut self, stereo: &mut [f32]) {
        if self.gain <= 0.0 {
            stereo.fill(0.0);
            self.silent.0 += 1;
            self.silent.1 += stereo.len() as u32 / 2;
            return;
        }
        for f in stereo.as_chunks_mut::<2>().0 {
            self.gain = (self.gain - self.step).max(0.0);
            f[0] *= self.gain;
            f[1] *= self.gain;
        }
    }

    /// Só há silêncio na placa: já pode parar.
    pub(crate) fn done(&self) -> bool {
        self.silent.0 >= Self::BLOCKS && self.silent.1 >= self.enough
    }
}

/// O programa está fechando: ver [`hush`].
pub(crate) static HUSH: AtomicBool = AtomicBool::new(false);

/// Cala o que estiver aberto, para o programa fechar sem barulho. Depois disto nada mais toca.
pub fn hush() {
    HUSH.store(true, SeqCst);
    if ALIVE.load(SeqCst) > 0 {
        std::thread::sleep(Duration::from_millis(150));
    }
}

/// Quantos estão abertos.
static ALIVE: AtomicU32 = AtomicU32::new(0);

pub(crate) struct Alive(());

impl Alive {
    #[cfg_attr(not(windows), allow(dead_code))]
    pub(crate) fn new() -> Self {
        ALIVE.fetch_add(1, SeqCst);
        Self(())
    }
}

impl Drop for Alive {
    fn drop(&mut self) {
        ALIVE.fetch_sub(1, SeqCst);
    }
}

/// O que estiver aberto aqui não deixa mais ninguém usar os dispositivos, nem este programa. Espera fechar o que já
/// está sendo fechado noutra thread; `false` = continua aberto.
pub fn wait_closed() -> bool {
    let until = Instant::now() + Duration::from_millis(1500);
    while ALIVE.load(SeqCst) > 0 {
        if Instant::now() > until {
            return false;
        }
        std::thread::sleep(Duration::from_millis(5));
    }
    true
}

impl Direct {
    /// O dispositivo sumiu ou o driver parou.
    pub fn broken(&self) -> bool {
        self.broken.load(Relaxed)
    }
}

#[cfg(windows)]
pub use crate::asio::{asio_drivers, asio_panel, open_asio};
#[cfg(windows)]
pub use crate::exclusive::open_exclusive;

/// Relógio dos instantes de [`Duplex`] (ns).
#[cfg(windows)]
pub fn clock_ns() -> u64 {
    use windows::Win32::System::Performance::{QueryPerformanceCounter, QueryPerformanceFrequency};
    static FREQUENCY: std::sync::OnceLock<u64> = std::sync::OnceLock::new();
    let (mut now, frequency) = (
        0i64,
        *FREQUENCY.get_or_init(|| {
            let mut f = 0i64;
            // SAFETY: ponteiro válido; não falha do Windows XP em diante.
            let _ = unsafe { QueryPerformanceFrequency(&mut f) };
            f.max(1) as u64
        }),
    );
    // SAFETY: ponteiro válido.
    let _ = unsafe { QueryPerformanceCounter(&mut now) };
    (u128::from(now as u64) * 1_000_000_000 / u128::from(frequency)) as u64
}

#[cfg(not(windows))]
mod elsewhere {
    use super::{Direct, DirectError, Make};

    pub fn clock_ns() -> u64 {
        0
    }

    pub fn asio_drivers() -> Vec<String> {
        Vec::new()
    }

    pub fn asio_panel() -> bool {
        false
    }

    pub fn open_asio(_: Option<&str>, _: u32, _: Make) -> Result<Direct, DirectError> {
        Err(DirectError::NoDriver)
    }

    pub fn open_exclusive(
        _: Option<&str>,
        _: Option<&str>,
        _: f64,
        _: Make,
    ) -> Result<Direct, DirectError> {
        Err(DirectError::Refused("só existe no Windows".into()))
    }
}
#[cfg(not(windows))]
pub use elsewhere::*;

#[cfg(test)]
mod tests {
    use super::Ending;

    /// O som baixa sem degrau, e os últimos blocos, os que a placa repetiria, são silêncio.
    #[test]
    fn ends_in_silence_without_a_step() {
        for (rate, frames) in [(48_000, 64), (48_000, 144), (44_100, 512), (48_000, 2048)] {
            let mut end = Ending::new(rate);
            let (mut all, mut last) = (vec![1.0f32], Vec::new());
            while !end.done() {
                let mut block = vec![1.0f32; 2 * frames];
                end.apply(&mut block);
                all.extend(block.iter().step_by(2));
                last.push(block.iter().all(|v| *v == 0.0));
            }
            assert!(all.windows(2).all(|w| (w[0] - w[1]).abs() < 0.002));
            assert!(last.iter().rev().take(3).all(|zero| *zero));
            let most = 0.04 * rate as f32 + 4.0 * frames as f32;
            assert!((all.len() as f32) < most, "{} amostras", all.len());
        }
    }
}
