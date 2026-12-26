//! Uma música aberta: antes de cantar, cantando e o resultado.

use super::AppError;
use super::settings::Difficulty;
use crate::stage::{Options, Running};

pub enum NoteKind {
    Normal,
    Golden,
    /// Falada ou livre: aparece, mas não pontua.
    Free,
}

pub struct NoteView {
    pub start: f64,
    pub end: f64,
    /// Semitons, 0 = C4.
    pub pitch: i32,
    pub kind: NoteKind,
    pub text: String,
}

/// Uma frase: notas de `first` até antes de `end`.
pub struct LineView {
    pub first: u32,
    pub end: u32,
}

pub struct SongView {
    pub artist: String,
    pub title: String,
    pub seconds: f64,
    pub bpm: f64,
    pub notes: Vec<NoteView>,
    pub lines: Vec<LineView>,
    /// Nota mais grave e mais aguda.
    pub low: i32,
    pub high: i32,
    pub golden: u32,
    /// Tom que o cantor usou da última vez nesta música, em semitons.
    pub tone: i32,
    /// Andamento em que a música está carregada (% do original; 100 = original).
    pub speed: u32,
    /// Dá para mudar o tom e o andamento (o programa que faz isso está instalado).
    pub can_change_tone: bool,
    /// Picos ao longo da música, de 0 a 1.
    pub wave: Vec<f32>,
    /// Picos da voz na mesma escala: a original no canto, a do cantor numa gravação. Vazio = não há.
    pub voice_wave: Vec<f32>,
    /// A curva da voz original começa à mostra.
    pub show_original: bool,
    /// O ponteiro de afinação começa à mostra.
    pub show_needle: bool,
    /// Os mostradores de embalo e de cobertura aparecem.
    pub show_momentum: bool,
    /// Em que dificuldade: a de agora ao cantar, a de quem cantou ao ouvir.
    pub difficulty: Difficulty,
    /// Tamanho deles (1 = médio).
    pub gauge_scale: f64,
    /// Caixas a partir das quais o medidor passa a aquecendo, embalado e pegando fogo.
    pub momentum_steps: Vec<u32>,
    /// Cobertura (0 a 1) a partir da qual o outro mostrador passa aos mesmos níveis.
    pub cover_steps: Vec<f64>,
    /// Escala de treino feita pelo programa.
    pub exercise: bool,
    /// Cantando como convidado: a nota fica só no histórico.
    pub guest: bool,
    /// Acertos em verde ao abrir (tecla L troca): caixa acertada e curva verdes por cima dela.
    pub green_hits: bool,
    /// Maior falha da detecção (s) que a curva liga por cima; 0 = quebra em toda falha.
    pub curve_gap: f64,
    /// Retorno da voz ao vivo: ligado e volume (dB).
    pub monitor: bool,
    pub monitor_db: f64,
    /// Último arquivo de voz usado no lugar do microfone (teste).
    pub voice_file: Option<String>,
    /// Volume mínimo (dB) e limiar de periodicidade do microfone.
    pub gate_db: f64,
    pub threshold: f64,
    /// Distância máxima até a nota para acertar (semitons): a caixa tem o dobro de altura.
    pub tolerance: f64,
    /// A voz é medida pelo SwiftF0 (em teste), e não pelo YIN.
    pub swift_f0: bool,
    /// Os dois detectores ouvem a mesma voz: a curva principal é a do YIN, e `rival_*` do [`Frame`] é a do SwiftF0.
    pub compare: bool,
    /// Para conferir a detecção: amostras por análise, análises por segundo, faixa (Hz) e dobra de oitava.
    pub window: u32,
    pub analyses: f64,
    pub min_hz: f64,
    pub max_hz: f64,
    pub any_octave: bool,
    /// A voz original está num arquivo separado e tem volume próprio.
    pub has_vocal: bool,
    pub music_volume: f64,
    pub vocal_volume: f64,
    /// A gravação começa ligada.
    pub record: bool,
    /// Recorde do cantor nesta música.
    pub best: Option<i64>,
    pub microphone: String,
    pub output: String,
    /// O dispositivo escolhido não estava ligado e foi usado o padrão do sistema.
    pub fallback: bool,
    /// Gravar esta música vai apagar tantas das mais antigas, para caber no limite.
    pub recordings_to_delete: u32,
    pub recordings_max_mb: f64,
}

/// Voz original, um ponto a cada `hop_s` desde o começo da música.
pub struct OriginalVoice {
    pub hop_s: f64,
    /// Semitons, 0 = C4; `NaN` = sem voz.
    pub pitch: Vec<f32>,
    pub level_db: Vec<f32>,
    /// Aperiodicidade; `NaN` onde o volume barrou antes.
    pub cmin: Vec<f32>,
    pub gate_db: f64,
    pub threshold: f64,
    /// Parte do arquivo com voz, de 0 a 1.
    pub coverage: f64,
}

/// Estado do áudio, para o diagnóstico.
pub struct AudioStatus {
    pub in_rate: u32,
    pub out_rate: u32,
    /// Latência informada pelo Windows (ms).
    pub in_ms: f64,
    pub out_ms: f64,
    /// Compensação de atraso em uso (ms).
    pub delay_ms: f64,
    /// Vezes em que faltou áudio na saída, e em que se perdeu voz do microfone.
    pub out_faults: u32,
    pub mic_faults: u32,
    /// Maior nível do microfone nesta música (dB, 0 = máximo) e amostras que estouraram.
    pub mic_peak_db: f64,
    pub clipped: u32,
}

/// Um retrato do canto, para desenhar um quadro.
pub struct Frame {
    /// Ponto da música que está sendo ouvido (s).
    pub t: f64,
    pub playing: bool,
    /// A música acabou.
    pub ended: bool,
    /// Passou da última nota.
    pub sung_all: bool,
    /// Um dispositivo de áudio foi desligado.
    pub lost: bool,
    pub recording: bool,
    /// A gravação não pôde ser feita; a música segue.
    pub record_failed: bool,
    pub points: u32,
    pub golden: u32,
    /// Embalo: sobe 1 a cada caixa acertada e cai a cada errada, conforme a dificuldade. Não muda a nota.
    pub momentum: u32,
    /// Quanto das últimas caixas foi cantado no tom, de 0 a 1; `NaN` = ainda são poucas.
    pub cover: f64,
    pub jumps: u32,
    pub level_db: f64,
    /// O microfone estourou há pouco (meio segundo).
    pub clipping: bool,
    /// Aperiodicidade da voz (0 = onda que se repete); `NaN` = o volume barrou antes.
    pub cmin: f64,
    /// Frequência detectada agora.
    pub hz: Option<f64>,
    /// Curva da voz no trecho pedido; `NaN` = sem voz.
    pub curve_t: Vec<f32>,
    pub curve_pitch: Vec<f32>,
    /// O mesmo do SwiftF0, quando se comparam os dois: curva, trechos acertados e nota.
    pub rival_t: Vec<f32>,
    pub rival_pitch: Vec<f32>,
    pub rival_hits: Vec<f32>,
    pub rival_points: u32,
    /// Trechos acertados, de três em três: número da nota, começo e fim (s).
    pub hits: Vec<f32>,
    /// Última frase terminada, com os pontos e a precisão dela (0 a 1).
    pub line: Option<u32>,
    pub line_points: u32,
    pub line_precision: f64,
    /// Precisão de cada frase, de 0 a 1; `NaN` = ainda não passou por ela.
    pub lines: Vec<f32>,
}

pub struct Place {
    pub name: String,
    /// Semitons.
    pub tone: i32,
    pub points: i64,
    /// É a nota que acabou de sair.
    pub now: bool,
}

pub struct Outcome {
    pub points: u32,
    pub precision: f64,
    pub coverage: f64,
    /// Chegou ao fim.
    pub completed: bool,
    /// Pulou trechos: só entra no placar se o cantor quiser.
    pub jumps: u32,
    /// Cantou menos de 80% da música.
    pub practice: bool,
    pub golden: u32,
    pub golden_total: u32,
    pub golden_points: u32,
    /// Frase mais afinada e a precisão dela.
    pub best_line: Option<String>,
    pub best_line_precision: f64,
    /// Maior embalo a que chegou, e se passou o do cantor nesta música.
    pub momentum: u32,
    pub momentum_record: bool,
    /// Cantou a música inteira sem errar nenhuma caixa.
    pub perfect: bool,
    /// Desvio médio nas notas acertadas, em centésimos de semitom.
    pub cents: Option<u32>,
    pub seconds: f64,
    /// Andamento (% do original).
    pub speed: u32,
    /// Cantou em outro tom ou andamento: a nota fica só no histórico, fora do placar.
    pub changed: bool,
    /// Escala de treino feita pelo programa.
    pub exercise: bool,
    /// Convidado: a nota fica só no histórico, fora do placar.
    pub guest: bool,
    /// Cantado com o detector em teste: a nota fica só no histórico.
    pub trial: bool,
    /// Comparando os detectores: a nota pelo SwiftF0 (`points` é a do YIN).
    pub rival_points: Option<u32>,
    pub recorded: bool,
    pub previous_best: Option<i64>,
    pub places: Vec<Place>,
}

/// O que `save` fez.
pub struct Saved {
    /// Gravações antigas que saíram para caber a nova.
    pub removed: u32,
    /// A sessão no histórico; `None` = nada foi guardado (não cantou nada, ou foi teste).
    pub session: Option<i64>,
    pub upload: super::online::UploadStatus,
}

impl Saved {
    pub(crate) fn nothing() -> Self {
        Self {
            removed: 0,
            session: None,
            upload: super::online::UploadStatus::NotEligible,
        }
    }
}

/// Uma música aberta, com o áudio ligado.
#[flutter_rust_bridge::frb(opaque)]
pub struct Stage(Running);

impl Stage {
    /// Abre o áudio e carrega a música inteira na memória.
    pub fn open(txt: String, singer: Option<i64>) -> Result<Stage, AppError> {
        Running::open(txt.into(), singer, Options::default()).map(Stage)
    }

    pub fn view(&self) -> Result<SongView, AppError> {
        self.0.view()
    }

    /// Curva da voz original no tom carregado; `None` = sem vocal separado. Demora cerca de 1 s.
    pub fn original(&self) -> Option<OriginalVoice> {
        self.0.original()
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn audio_status(&self) -> AudioStatus {
        self.0.audio_status()
    }

    /// Muda o tom (-6 a 6 semitons) e o andamento (50 a 150% do original, de 5 em 5) juntos, e descarta
    /// o que foi cantado. Notas e tempos mudam: pedir [`Self::view`] de novo. Demora na primeira vez: ver
    /// `busy_progress` e `cancel_busy`.
    pub fn set_tone(&self, tone: i32, speed: u32) -> Result<(), AppError> {
        self.0.set_tone(tone, speed)
    }

    /// Reabre os mesmos dispositivos depois de `lost`. Volta ao começo da frase, em pausa.
    pub fn reconnect(&self) -> Result<(), AppError> {
        self.0.reconnect()
    }

    /// Este tom e andamento já estão preparados e abrem na hora.
    pub fn tone_ready(&self, tone: i32, speed: u32) -> bool {
        self.0.tone_ready(tone, speed)
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn set_volumes(&self, music: f64, vocal: f64) {
        self.0.set_volumes(music as f32, vocal as f32);
    }

    /// Liga ou desliga o retorno da voz ao vivo e acerta o volume (dB). Fica salvo.
    pub fn set_monitor(&self, on: bool, gain_db: f64) -> Result<(), AppError> {
        self.0.set_monitor(on, gain_db)
    }

    /// Quem vai cantar: escolhido por último, com a música aberta e o tom pronto.
    pub fn set_singer(&self, singer: Option<i64>) -> Result<(), AppError> {
        self.0.set_singer(singer)
    }

    /// Teste: a voz de um arquivo (que começa junto com a música) no lugar do microfone; `None` volta ao
    /// microfone. Com o arquivo, não grava nem salva a sessão.
    pub fn set_voice_input(&self, path: Option<String>) -> Result<(), AppError> {
        self.0.set_voice_input(path.map(Into::into))
    }

    /// Volume da voz do arquivo que toca no teste (0 = muda). A detecção não muda.
    #[flutter_rust_bridge::frb(sync)]
    pub fn set_voice_volume(&self, volume: f64) {
        self.0.set_voice_volume(volume as f32);
    }

    /// O arquivo no lugar do microfone, se há um.
    #[flutter_rust_bridge::frb(sync)]
    pub fn voice_input(&self) -> Option<String> {
        self.0.voice_input().map(|p| p.display().to_string())
    }

    /// Começa do zero, ou recomeça descartando o que foi cantado.
    #[flutter_rust_bridge::frb(sync)]
    pub fn sing(&self, record: bool) {
        self.0.sing(record);
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn play(&self) {
        self.0.play();
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn pause(&self) {
        self.0.pause();
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn seek(&self, t: f64) {
        self.0.seek(t);
    }

    /// Retrato de agora, com a curva de `before` segundos atrás até `after` segundos à frente.
    #[flutter_rust_bridge::frb(sync)]
    pub fn frame(&self, before: f64, after: f64) -> Frame {
        self.0.frame(before, after)
    }

    pub fn outcome(&self) -> Result<Outcome, AppError> {
        self.0.outcome()
    }

    /// Guarda a sessão e a gravação, se houver.
    pub fn save(&self, ranked: bool) -> Result<Saved, AppError> {
        self.0.save(ranked)
    }

    pub fn discard(&self) {
        self.0.discard();
    }

    /// Anota que a tela ficou `ms` sem quadro novo no ponto `t` da música.
    #[flutter_rust_bridge::frb(sync)]
    pub fn note_stall(&self, t: f64, ms: f64) {
        self.0.note_stall(t, ms);
    }

    /// Desliga o áudio. O que não foi salvo se perde.
    pub fn close(&self) {
        self.0.close();
    }
}
