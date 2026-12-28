//! Driver ASIO (o ASIO4ALL ou o da própria placa), falando direto com a interface binária dele, sem o SDK da Steinberg.
//!
//! O ASIO só admite um driver aberto por vez, e o driver vive numa thread com fila de mensagens do Windows, de onde
//! sai a janela de ajustes dele. Essa thread ([`host`]) começa na primeira vez e fica até o programa fechar.

use crate::direct::{
    Alive, Direct, DirectError, Duplex, Ending, HUSH, Make, clock_ns, wait_closed,
};
use std::ffi::c_void;
use std::ptr::null_mut;
use std::sync::atomic::{AtomicBool, AtomicPtr, AtomicU64, Ordering::*};
use std::sync::mpsc::{Receiver, RecvTimeoutError, Sender, channel};
use std::sync::{Arc, OnceLock};
use std::time::{Duration, Instant};
use windows::Win32::System::Com::{
    CLSCTX_INPROC_SERVER, CLSIDFromString, COINIT_APARTMENTTHREADED, CoInitializeEx,
};
use windows::Win32::UI::WindowsAndMessaging::{
    DispatchMessageW, GetDesktopWindow, MSG, PM_REMOVE, PeekMessageW, TranslateMessage,
};
use windows::core::{GUID, HRESULT, HSTRING};
use winreg::RegKey;
use winreg::enums::HKEY_LOCAL_MACHINE;

/// Quanto esperar um driver que não responde.
const PATIENCE: Duration = Duration::from_secs(15);
/// Sem nenhum bloco por este tempo, o driver parou.
const STALLED: Duration = Duration::from_secs(1);
/// Depois de falhar, o driver fica carregado por este tempo, para a pessoa abrir a janela de ajustes dele.
const KEEP_FAILED: Duration = Duration::from_secs(300);
/// Quem tenta de novo usa o mesmo driver, senão a janela dele fecharia no meio dos ajustes. Tentativas até descarregar
/// e carregar de novo, se a janela não foi aberta há pouco.
const TRIES: u32 = 5;
const PANEL_IN_USE: Duration = Duration::from_secs(120);
const RATE: f64 = 48_000.0;

/// (nome, identificação) dos drivers instalados.
fn installed() -> Vec<(String, GUID)> {
    let Ok(root) = RegKey::predef(HKEY_LOCAL_MACHINE).open_subkey("SOFTWARE\\ASIO") else {
        return Vec::new();
    };
    let read = |key: String| {
        let k = root.open_subkey(&key).ok()?;
        let id: String = k.get_value("CLSID").ok()?;
        // SAFETY: o texto termina em zero e vive até o fim da chamada.
        let id = unsafe { CLSIDFromString(&HSTRING::from(id.trim())) }.ok()?;
        let name: Option<String> = k.get_value("Description").ok();
        Some((name.filter(|n| !n.trim().is_empty()).unwrap_or(key), id))
    };
    root.enum_keys().flatten().filter_map(read).collect()
}

/// Nomes dos drivers ASIO instalados.
pub fn asio_drivers() -> Vec<String> {
    installed().into_iter().map(|d| d.0).collect()
}

type This = *mut c_void;

/// Os métodos de IASIO, na ordem do padrão, depois dos três de IUnknown.
#[repr(C)]
struct Methods {
    query: usize,
    add_ref: usize,
    release: unsafe extern "system" fn(This) -> u32,
    init: unsafe extern "system" fn(This, *mut c_void) -> i32,
    driver_name: unsafe extern "system" fn(This, *mut u8),
    driver_version: usize,
    error_message: unsafe extern "system" fn(This, *mut u8),
    start: unsafe extern "system" fn(This) -> i32,
    stop: unsafe extern "system" fn(This) -> i32,
    channels: unsafe extern "system" fn(This, *mut i32, *mut i32) -> i32,
    latencies: usize,
    buffer_size: unsafe extern "system" fn(This, *mut i32, *mut i32, *mut i32, *mut i32) -> i32,
    can_rate: unsafe extern "system" fn(This, f64) -> i32,
    get_rate: unsafe extern "system" fn(This, *mut f64) -> i32,
    set_rate: unsafe extern "system" fn(This, f64) -> i32,
    clock_sources: usize,
    set_clock: usize,
    position: usize,
    channel_info: unsafe extern "system" fn(This, *mut ChannelInfo) -> i32,
    create_buffers:
        unsafe extern "system" fn(This, *mut BufferInfo, i32, i32, *const Callbacks) -> i32,
    dispose_buffers: unsafe extern "system" fn(This) -> i32,
    control_panel: unsafe extern "system" fn(This) -> i32,
    future: usize,
    output_ready: unsafe extern "system" fn(This) -> i32,
}

#[repr(C, packed(4))]
#[derive(Clone, Copy)]
struct BufferInfo {
    is_input: i32,
    channel: i32,
    halves: [*mut u8; 2],
}

#[repr(C, packed(4))]
struct ChannelInfo {
    channel: i32,
    is_input: i32,
    active: i32,
    group: i32,
    kind: i32,
    name: [u8; 32],
}

#[repr(C)]
struct Callbacks {
    switch: extern "C" fn(i32, i32),
    rate_changed: extern "C" fn(f64),
    message: extern "C" fn(i32, i32, *mut c_void, *mut f64) -> i32,
    switch_time: extern "C" fn(*mut c_void, i32, i32) -> *mut c_void,
}

/// Como a amostra está guardada.
#[derive(Clone, Copy, Debug, PartialEq)]
enum Kind {
    I16,
    I24,
    /// Inteiro de 32 bits em que este valor é o máximo.
    I32(f64),
    F32,
    F64,
}

impl Kind {
    fn of(code: i32) -> Option<Self> {
        Some(match code {
            16 => Self::I16,
            17 => Self::I24,
            18 => Self::I32(2_147_483_648.0),
            19 => Self::F32,
            20 => Self::F64,
            24 => Self::I32(32_768.0),
            25 => Self::I32(131_072.0),
            26 => Self::I32(524_288.0),
            27 => Self::I32(8_388_608.0),
            _ => return None,
        })
    }

    /// # Safety
    /// `p` aponta para pelo menos `i + 1` amostras deste tipo.
    unsafe fn read(self, p: *const u8, i: usize) -> f32 {
        // SAFETY: garantido por quem chama.
        unsafe {
            match self {
                Self::I16 => f32::from(p.cast::<i16>().add(i).read_unaligned()) / 32_768.0,
                Self::I24 => {
                    let [a, b, c] = p.cast::<[u8; 3]>().add(i).read();
                    (i32::from_le_bytes([0, a, b, c]) >> 8) as f32 / 8_388_608.0
                }
                Self::I32(full) => {
                    (f64::from(p.cast::<i32>().add(i).read_unaligned()) / full) as f32
                }
                Self::F32 => p.cast::<f32>().add(i).read_unaligned(),
                Self::F64 => p.cast::<f64>().add(i).read_unaligned() as f32,
            }
        }
    }

    /// # Safety
    /// `p` aponta para pelo menos `i + 1` amostras deste tipo.
    unsafe fn write(self, p: *mut u8, i: usize, v: f32) {
        let v = v.clamp(-1.0, 1.0);
        // SAFETY: garantido por quem chama.
        unsafe {
            match self {
                Self::I16 => p
                    .cast::<i16>()
                    .add(i)
                    .write_unaligned((v * 32_767.0) as i16),
                Self::I24 => {
                    let [a, b, c, _] = ((v * 8_388_607.0) as i32).to_le_bytes();
                    p.cast::<[u8; 3]>().add(i).write([a, b, c]);
                }
                Self::I32(full) => {
                    let v = (f64::from(v) * (full - 1.0)) as i32;
                    p.cast::<i32>().add(i).write_unaligned(v);
                }
                Self::F32 => p.cast::<f32>().add(i).write_unaligned(v),
                Self::F64 => p.cast::<f64>().add(i).write_unaligned(f64::from(v)),
            }
        }
    }
}

/// O driver carregado. Solto, é descarregado.
struct Driver(This);

impl Driver {
    fn load(id: &GUID) -> Result<Self, DirectError> {
        // Pela convenção do ASIO, a interface pedida é a própria identificação do driver, e o crate `windows` só
        // aceita interfaces que ele conhece: por isso a função direta.
        #[link(name = "ole32")]
        unsafe extern "system" {
            fn CoCreateInstance(
                class: *const GUID,
                outer: *mut c_void,
                context: u32,
                interface: *const GUID,
                out: *mut This,
            ) -> HRESULT;
        }
        let mut p: This = null_mut();
        // SAFETY: ponteiros válidos; o COM desta thread já foi iniciado.
        let r = unsafe { CoCreateInstance(id, null_mut(), CLSCTX_INPROC_SERVER.0, id, &mut p) };
        if r.is_err() || p.is_null() {
            return Err(refused(format!(
                "o driver ASIO não carregou ({:#010x})",
                r.0
            )));
        }
        let d = Self(p);
        // SAFETY: `p` é um driver ASIO vivo; a janela é só a mãe da de ajustes.
        if unsafe { (d.methods().init)(d.0, GetDesktopWindow().0) } == 0 {
            return Err(d.fail("o driver não iniciou", 0));
        }
        Ok(d)
    }

    fn methods(&self) -> &Methods {
        // SAFETY: todo objeto COM começa pelo ponteiro da tabela de métodos, e `self` o mantém vivo.
        unsafe { &**self.0.cast::<*const Methods>() }
    }

    fn fail(&self, what: &str, code: i32) -> DirectError {
        let mut b = [0u8; 256];
        // SAFETY: o padrão pede 124 bytes; há folga.
        unsafe { (self.methods().error_message)(self.0, b.as_mut_ptr()) };
        refused(format!("{what} ({code}) {}", text(&b)))
    }

    fn check(&self, what: &str, code: i32) -> Result<(), DirectError> {
        if code == 0 {
            Ok(())
        } else {
            Err(self.fail(what, code))
        }
    }
}

impl Drop for Driver {
    fn drop(&mut self) {
        // SAFETY: última referência.
        unsafe { (self.methods().release)(self.0) };
    }
}

fn refused(detail: String) -> DirectError {
    DirectError::Refused(detail)
}

fn text(b: &[u8]) -> String {
    let end = b.iter().position(|c| *c == 0).unwrap_or(b.len());
    b[..end].iter().map(|c| char::from(*c)).collect()
}

/// Tudo o que a callback usa.
struct Context {
    path: Box<dyn Duplex>,
    ins: Vec<([*mut u8; 2], Kind)>,
    outs: Vec<([*mut u8; 2], Kind)>,
    frames: usize,
    block_ns: u64,
    last_ns: u64,
    voice: Vec<f32>,
    sound: Vec<f32>,
    driver: This,
    /// O driver quer saber quando a saída ficou pronta.
    tell_ready: bool,
    ending: Ending,
}

static CONTEXT: AtomicPtr<Context> = AtomicPtr::new(null_mut());
/// Uma callback está usando o contexto agora.
static BUSY: AtomicBool = AtomicBool::new(false);
static BLOCKS: AtomicU64 = AtomicU64::new(0);
static RESET: AtomicBool = AtomicBool::new(false);
static LOST: AtomicBool = AtomicBool::new(false);
/// Vai parar: o som baixa até só haver silêncio na placa, e então `ENDED`.
static ENDING: AtomicBool = AtomicBool::new(false);
static ENDED: AtomicBool = AtomicBool::new(false);

extern "C" fn switch(half: i32, _direct: i32) {
    if BUSY.swap(true, SeqCst) {
        return;
    }
    let c = CONTEXT.load(SeqCst);
    if !c.is_null() {
        // SAFETY: quem libera o contexto primeiro o tira de `CONTEXT` e depois espera `BUSY`.
        unsafe { block(&mut *c, (half & 1) as usize) };
    }
    BLOCKS.fetch_add(1, Relaxed);
    BUSY.store(false, SeqCst);
}

/// # Safety
/// Os ponteiros do contexto são os que o driver deu, com `frames` amostras cada.
unsafe fn block(c: &mut Context, half: usize) {
    let now = clock_ns();
    // Um bloco que chega com mais de dois de atraso já faltou na placa.
    if LOST.swap(false, Relaxed) || (c.last_ns > 0 && now - c.last_ns > 2 * c.block_ns + 1_000_000)
    {
        c.path.lost(false);
    }
    c.last_ns = now;
    // SAFETY: garantido por quem chama.
    unsafe {
        for (n, (halves, kind)) in c.ins.iter().enumerate() {
            for i in 0..c.frames {
                c.voice[2 * i + n] = kind.read(halves[half], i);
            }
        }
        if c.ins.len() == 1 {
            for f in c.voice.as_chunks_mut::<2>().0 {
                f[1] = f[0];
            }
        }
        // Só o tamanho do bloco: o que o driver informa não bate com o medido, e a calibração cobre o resto.
        c.path.input(&c.voice, now.saturating_sub(c.block_ns));
        c.path.output(&mut c.sound, now + c.block_ns);
        if ENDING.load(SeqCst) || HUSH.load(Relaxed) {
            c.ending.apply(&mut c.sound);
            ENDED.store(c.ending.done(), SeqCst);
        }
        for (n, (halves, kind)) in c.outs.iter().enumerate() {
            for i in 0..c.frames {
                let v = if c.outs.len() == 1 {
                    0.5 * (c.sound[2 * i] + c.sound[2 * i + 1])
                } else {
                    c.sound[2 * i + n]
                };
                kind.write(halves[half], i, v);
            }
        }
        if c.tell_ready {
            let m = &**c.driver.cast::<*const Methods>();
            (m.output_ready)(c.driver);
        }
    }
}

extern "C" fn switch_time(time: *mut c_void, half: i32, direct: i32) -> *mut c_void {
    switch(half, direct);
    time
}

extern "C" fn rate_changed(_: f64) {
    RESET.store(true, SeqCst);
}

extern "C" fn message(what: i32, value: i32, _: *mut c_void, _: *mut f64) -> i32 {
    match what {
        // Quais destas perguntas entendemos.
        1 => i32::from((1..=6).contains(&value)),
        2 => 2,
        // O driver mudou (janela de ajustes): reabrir, mas fora daqui.
        3 | 4 => {
            RESET.store(true, SeqCst);
            1
        }
        5 => {
            LOST.store(true, Relaxed);
            1
        }
        6 => 1,
        _ => 0,
    }
}

static CALLBACKS: Callbacks = Callbacks {
    switch,
    rate_changed,
    message,
    switch_time,
};

/// Um driver tocando.
struct Stream {
    driver: Driver,
    context: *mut Context,
    rate: u32,
    frames: u32,
}

/// O bloco pedido, dentro do que o driver aceita.
fn fit(want: i32, least: i32, most: i32, step: i32) -> i32 {
    let n = want.clamp(least, most.max(least));
    match step {
        // Só potências de 2 a partir do menor.
        -1 => {
            let mut p = least.max(1);
            while p < n {
                p *= 2;
            }
            p.min(most.max(least))
        }
        s if s > 1 => least + (n - least) / s * s,
        _ => n,
    }
}

impl Stream {
    /// `fixed`: num reinício, a taxa que o programa já usa. Se falhar, devolve o driver, para a janela
    /// de ajustes dele poder abrir.
    fn start(
        driver: Driver,
        want: u32,
        fixed: Option<u32>,
        path: impl FnOnce(u32) -> Box<dyn Duplex>,
    ) -> Result<Self, (Driver, DirectError)> {
        match prepare(&driver, want, fixed) {
            Ok((ins, outs, rate, frames)) => {
                let block_ns = u64::from(frames) * 1_000_000_000 / u64::from(rate);
                let m = driver.methods();
                // SAFETY: driver vivo, com os blocos criados.
                let tell_ready = unsafe { (m.output_ready)(driver.0) } == 0;
                let context = Box::into_raw(Box::new(Context {
                    path: path(rate),
                    ins,
                    outs,
                    frames: frames as usize,
                    block_ns,
                    last_ns: 0,
                    voice: vec![0.0; 2 * frames as usize],
                    sound: vec![0.0; 2 * frames as usize],
                    driver: driver.0,
                    tell_ready,
                    ending: Ending::new(rate),
                }));
                ENDING.store(false, SeqCst);
                ENDED.store(false, SeqCst);
                CONTEXT.store(context, SeqCst);
                // SAFETY: driver vivo, com os blocos criados.
                let started = unsafe { (m.start)(driver.0) };
                let s = Self {
                    driver,
                    context,
                    rate,
                    frames,
                };
                if started == 0 {
                    Ok(s)
                } else {
                    let e = s.driver.fail("o driver não começou a tocar", started);
                    Err((s.stop().0, e))
                }
            }
            Err(e) => Err((driver, e)),
        }
    }

    /// Espera a placa ficar só com silêncio. Um driver que já não chama não tem o que esperar.
    fn quiet(&self) {
        ENDING.store(true, SeqCst);
        let since = Instant::now();
        let mut seen = (BLOCKS.load(Relaxed), since);
        while !ENDED.load(SeqCst)
            && seen.1.elapsed() < Duration::from_millis(100)
            && since.elapsed() < Duration::from_millis(400)
        {
            std::thread::sleep(Duration::from_millis(1));
            let blocks = BLOCKS.load(Relaxed);
            if blocks != seen.0 {
                seen = (blocks, Instant::now());
            }
        }
    }

    fn stop(self) -> (Driver, Box<dyn Duplex>) {
        let m = self.driver.methods();
        self.quiet();
        // SAFETY: driver vivo.
        unsafe { (m.stop)(self.driver.0) };
        CONTEXT.store(null_mut(), SeqCst);
        // Uma callback pode estar no meio.
        while BUSY.load(SeqCst) {
            std::thread::sleep(Duration::from_millis(1));
        }
        // SAFETY: ninguém mais alcança o contexto, que veio de `Box::into_raw`; os blocos não são mais usados.
        let context = unsafe {
            (m.dispose_buffers)(self.driver.0);
            Box::from_raw(self.context)
        };
        (self.driver, context.path)
    }
}

type Sides = Vec<([*mut u8; 2], Kind)>;

fn prepare(
    d: &Driver,
    want: u32,
    fixed: Option<u32>,
) -> Result<(Sides, Sides, u32, u32), DirectError> {
    let m = d.methods();
    let (mut inputs, mut outputs) = (0, 0);
    // SAFETY: em toda a função, driver vivo e ponteiros válidos durante cada chamada.
    let r = unsafe { (m.channels)(d.0, &mut inputs, &mut outputs) };
    d.check("canais", r)?;
    if inputs < 1 {
        return Err(DirectError::NoInput);
    }
    if outputs < 1 {
        return Err(DirectError::NoOutput);
    }
    let hz = fixed.map_or(RATE, f64::from);
    let mut rate = 0.0;
    // SAFETY: ver acima.
    unsafe {
        if (m.can_rate)(d.0, hz) == 0 {
            (m.set_rate)(d.0, hz);
        }
        let r = (m.get_rate)(d.0, &mut rate);
        d.check("taxa", r)?;
    }
    if !(8_000.0..=192_000.0).contains(&rate) || fixed.is_some_and(|f| f64::from(f) != rate) {
        return Err(refused(format!("o driver está em {rate} Hz")));
    }
    let (mut least, mut most, mut best, mut step) = (0, 0, 0, 0);
    // SAFETY: ver acima.
    let r = unsafe { (m.buffer_size)(d.0, &mut least, &mut most, &mut best, &mut step) };
    d.check("tamanho do bloco", r)?;
    let mut infos: Vec<BufferInfo> = [(1, inputs), (0, outputs)]
        .into_iter()
        .flat_map(|(is_input, n)| {
            (0..n.min(2)).map(move |channel| BufferInfo {
                is_input,
                channel,
                halves: [null_mut(); 2],
            })
        })
        .collect();
    let mut create = |frames: i32| {
        // SAFETY: ver acima; as callbacks são estáticas.
        unsafe {
            (m.create_buffers)(
                d.0,
                infos.as_mut_ptr(),
                infos.len() as i32,
                frames,
                &raw const CALLBACKS,
            )
        }
    };
    let mut frames = fit(want as i32, least, most, step);
    let mut r = create(frames);
    if r != 0 && frames != best {
        frames = best;
        r = create(frames);
    }
    d.check("blocos", r)?;
    let mut sides = [Sides::new(), Sides::new()];
    for b in &infos {
        let mut c = ChannelInfo {
            channel: b.channel,
            is_input: b.is_input,
            active: 0,
            group: 0,
            kind: -1,
            name: [0; 32],
        };
        // SAFETY: ver acima.
        unsafe { (m.channel_info)(d.0, &mut c) };
        let code = c.kind;
        let (Some(kind), halves) = (Kind::of(code), b.halves) else {
            // SAFETY: ver acima; os blocos não chegaram a ser usados.
            unsafe { (m.dispose_buffers)(d.0) };
            return Err(refused(format!("amostras do tipo {code}")));
        };
        sides[usize::from(b.is_input == 0)].push((halves, kind));
    }
    let [ins, outs] = sides;
    Ok((ins, outs, rate as u32, frames as u32))
}

type Opened = Result<(u32, u32, String), DirectError>;

enum Order {
    Open {
        name: Option<String>,
        frames: u32,
        make: Make,
        broken: Arc<AtomicBool>,
        reply: Sender<Opened>,
    },
    /// Só se ainda for este o que toca.
    Close(Arc<AtomicBool>, Sender<()>),
    Panel(Sender<bool>),
}

fn host() -> &'static std::sync::Mutex<Sender<Order>> {
    static HOST: OnceLock<std::sync::Mutex<Sender<Order>>> = OnceLock::new();
    HOST.get_or_init(|| {
        let (orders, inbox) = channel();
        std::thread::spawn(move || serve(&inbox));
        std::sync::Mutex::new(orders)
    })
}

fn send(order: Order) {
    let h = host()
        .lock()
        .unwrap_or_else(std::sync::PoisonError::into_inner);
    let _ = h.send(order);
}

struct Playing {
    stream: Stream,
    id: GUID,
    want: u32,
    broken: Arc<AtomicBool>,
    /// Blocos na última vez em que andaram, e quando.
    seen: (u64, Instant),
}

/// O driver que não abriu os dispositivos, ainda carregado.
struct Failed {
    id: GUID,
    driver: Driver,
    since: Instant,
    tries: u32,
}

fn serve(inbox: &Receiver<Order>) {
    // O padrão exige uma thread com fila de mensagens própria.
    // SAFETY: esta thread é só nossa.
    let _ = unsafe { CoInitializeEx(None, COINIT_APARTMENTTHREADED) };
    let mut playing: Option<Playing> = None;
    let mut failed: Option<Failed> = None;
    let mut panel: Option<Instant> = None;
    loop {
        pump_messages();
        match inbox.recv_timeout(Duration::from_millis(10)) {
            Ok(Order::Open {
                name,
                frames,
                make,
                broken,
                reply,
            }) => {
                if let Some(p) = playing.take() {
                    p.broken.store(true, Relaxed);
                    drop(p.stream.stop());
                }
                let adjusting = panel.is_some_and(|p| p.elapsed() < PANEL_IN_USE);
                failed = failed.filter(|f| adjusting || f.tries < TRIES);
                let r = start(name.as_deref(), frames, make, &mut failed);
                let _ = reply.send(match r {
                    Ok((stream, name, id)) => {
                        let shown = (stream.rate, stream.frames, name);
                        playing = Some(Playing {
                            stream,
                            id,
                            want: frames,
                            broken,
                            seen: (BLOCKS.load(Relaxed), Instant::now()),
                        });
                        Ok(shown)
                    }
                    Err(e) => Err(e),
                });
            }
            Ok(Order::Close(which, done)) => {
                if let Some(p) = playing.take_if(|p| Arc::ptr_eq(&p.broken, &which)) {
                    drop(p.stream.stop());
                }
                let _ = done.send(());
            }
            Ok(Order::Panel(reply)) => {
                let d = playing.as_ref().map(|p| &p.stream.driver);
                let d = d.or(failed.as_ref().map(|f| &f.driver));
                let _ = reply.send(d.is_some());
                if let Some(d) = d {
                    panel = Some(Instant::now());
                    // SAFETY: driver vivo, na thread dele.
                    unsafe { (d.methods().control_panel)(d.0) };
                }
            }
            Err(RecvTimeoutError::Timeout) => {}
            Err(RecvTimeoutError::Disconnected) => return,
        }
        if failed
            .as_ref()
            .is_some_and(|f| f.since.elapsed() > KEEP_FAILED)
        {
            failed = None;
        }
        if RESET.swap(false, SeqCst)
            && let Some(p) = playing.take()
        {
            let rate = p.stream.rate;
            let (driver, path) = p.stream.stop();
            match Stream::start(driver, p.want, Some(rate), |_| path) {
                Ok(stream) => {
                    playing = Some(Playing {
                        stream,
                        seen: (BLOCKS.load(Relaxed), Instant::now()),
                        ..p
                    });
                }
                Err((driver, _)) => {
                    p.broken.store(true, Relaxed);
                    failed = Some(Failed {
                        id: p.id,
                        driver,
                        since: Instant::now(),
                        tries: 0,
                    });
                }
            }
        }
        if let Some(p) = &mut playing {
            let blocks = BLOCKS.load(Relaxed);
            if blocks != p.seen.0 {
                p.seen = (blocks, Instant::now());
            } else if p.seen.1.elapsed() > STALLED {
                p.broken.store(true, Relaxed);
            }
        }
    }
}

fn start(
    name: Option<&str>,
    frames: u32,
    make: Make,
    failed: &mut Option<Failed>,
) -> Result<(Stream, String, GUID), DirectError> {
    let mut all = installed().into_iter();
    let found = match name {
        Some(n) => all.find(|d| d.0 == n),
        None => all.next(),
    };
    let (shown, id) = found.ok_or(DirectError::NoDriver)?;
    let kept = failed.take().filter(|f| f.id == id);
    let tries = kept.as_ref().map_or(0, |f| f.tries) + 1;
    let driver = match kept {
        Some(f) => f.driver,
        None => Driver::load(&id)?,
    };
    RESET.store(false, SeqCst);
    LOST.store(false, Relaxed);
    Stream::start(driver, frames, None, make)
        .map(|s| (s, shown, id))
        .map_err(|(driver, e)| {
            *failed = Some(Failed {
                id,
                driver,
                since: Instant::now(),
                tries,
            });
            e
        })
}

fn pump_messages() {
    let mut m = MSG::default();
    // SAFETY: a fila é a desta thread.
    unsafe {
        while PeekMessageW(&mut m, None, 0, 0, PM_REMOVE).as_bool() {
            let _ = TranslateMessage(&m);
            DispatchMessageW(&m);
        }
    }
}

/// Fecha o driver ao ser solto e espera ele largar a placa.
struct Closer(Arc<AtomicBool>);

impl Drop for Closer {
    fn drop(&mut self) {
        let (done, wait) = channel();
        send(Order::Close(self.0.clone(), done));
        let _ = wait.recv_timeout(PATIENCE);
    }
}

/// `name`: nome exato do driver; `None` = o primeiro. `frames`: bloco desejado; o driver pode usar outro.
pub fn open_asio(name: Option<&str>, frames: u32, make: Make) -> Result<Direct, DirectError> {
    wait_closed();
    let broken = Arc::new(AtomicBool::new(false));
    let (reply, answer) = channel();
    send(Order::Open {
        name: name.map(String::from),
        frames,
        make,
        broken: broken.clone(),
        reply,
    });
    match answer.recv_timeout(PATIENCE) {
        Ok(Ok((rate, frames, name))) => Ok(Direct {
            rate,
            frames,
            in_name: name.clone(),
            out_name: name,
            broken: broken.clone(),
            _keep: Box::new(Closer(broken)),
            _alive: Alive::new(),
        }),
        Ok(Err(e)) => Err(e),
        Err(_) => {
            // Se ainda abrir, fecha em seguida.
            send(Order::Close(broken, channel().0));
            Err(refused("o driver ASIO não respondeu".into()))
        }
    }
}

/// Abre a janela de ajustes do driver em uso (ou do que acabou de falhar). `false` = não há nenhum.
pub fn asio_panel() -> bool {
    let (reply, answer) = channel();
    send(Order::Panel(reply));
    answer.recv_timeout(PATIENCE).unwrap_or(false)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn samples_survive_every_kind() {
        for code in (16..=20).chain(24..=27) {
            let kind = Kind::of(code).unwrap();
            for v in [-1.0f32, -0.5, 0.0, 0.25, 0.999] {
                let mut b = [0u8; 16];
                // SAFETY: cabem duas amostras de até 8 bytes.
                let back = unsafe {
                    kind.write(b.as_mut_ptr(), 1, v);
                    kind.read(b.as_ptr(), 1)
                };
                assert!((back - v).abs() < 1e-4, "{kind:?} {v} {back}");
            }
        }
        assert_eq!(Kind::of(1), None);
    }

    #[test]
    fn blocks_fit_what_the_driver_takes() {
        assert_eq!(fit(128, 64, 2048, 8), 128);
        assert_eq!(fit(128, 256, 2048, 8), 256);
        assert_eq!(fit(100, 64, 2048, 8), 96);
        assert_eq!(fit(128, 64, 1024, -1), 128);
        assert_eq!(fit(200, 64, 1024, -1), 256);
        assert_eq!(fit(128, 512, 512, 0), 512);
    }
}
