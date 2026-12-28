pub mod app;
pub mod create;
pub mod exercise;
pub mod library;
pub mod online;
pub mod prepare;
pub mod recordings;
pub mod scores;
pub mod settings;
pub mod share;
pub mod stage;
pub mod update;
pub mod usdb;
pub mod usdb_queue;

/// O que pode dar errado. A frase é escolhida na interface.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Problem {
    NoMicrophone,
    NoOutput,
    /// O dispositivo existe, mas não abriu.
    AudioDevice,
    /// O modo exclusivo ou o ASIO não abriu; o detalhe é o motivo.
    SoundMode,
    /// O `.txt` não dá para ler; o detalhe é a linha, quando se sabe.
    BrokenSong,
    MusicMissing,
    MusicUnreadable,
    EmptyName,
    /// Outro usuário já usa esse nome.
    NameTaken,
    NewerDatabase,
    Storage,
    /// Sem o UVR, que traz o programa que muda o tom.
    ToneToolMissing,
    ToneFailed,
    Cancelled,
    /// O arquivo da gravação sumiu.
    VoiceMissing,
    ExportFailed,
    /// Sem o UVR, que traz o ffmpeg, que faz o vídeo.
    VideoToolMissing,
    /// A calibração tocou, mas o microfone não ouviu.
    NotHeard,
    /// Sem o Ultimate Vocal Remover, que separa a voz.
    UvrMissing,
    /// O instalador do UVR fechou sem instalar.
    UvrUnfinished,
    /// O instalador da versão nova fechou sem instalar.
    UpdateUnfinished,
    /// Já existe uma pasta de música com esse nome.
    FolderExists,
    /// O yt-dlp não baixou a música.
    DownloadFailed,
    /// O vídeo tem restrição de idade e a conta do YouTube está desligada nas configurações.
    AgeRestricted,
    /// Restrição de idade mesmo com a conta: sem login no YouTube naquele navegador, ou idade não confirmada.
    AgeRestrictedAccount,
    /// O yt-dlp não leu os cookies do navegador ou do arquivo escolhido.
    CookiesFailed,
    /// O UVR não separou.
    SeparationFailed,
    /// O modelo escolhido não separa a voz do resto.
    NoStems,
    /// Uma ferramenta ou o modelo não baixou.
    NetworkFailed,
    /// O arquivo baixado não é o do site oficial.
    Corrupted,
    /// Falta espaço no disco; o detalhe é a pasta.
    DiskFull,
    /// A busca no USDB está desligada (falta a autorização do site; ver `api/usdb.rs`).
    UsdbOff,
    /// Usuário ou senha do USDB errados.
    UsdbLoginInvalid,
    /// O USDB não aceitou o cadastro (nome em uso, e-mail inválido...).
    UsdbRegisterRefused,
    /// O USDB diz que não estamos logados, mesmo depois de entrar de novo.
    UsdbNotLoggedIn,
    /// A página do USDB veio diferente do esperado: o site mudou e o programa precisa de conserto.
    UsdbSiteChanged,
    /// O USDB pediu para esperar (pedidos demais).
    UsdbBusy,
    /// Sem resposta do USDB (internet, site fora do ar).
    UsdbUnreachable,
    /// Criar música: falta título, artista ou letra.
    CreateText,
    /// Criar música: falta o vídeo, a música ou a voz.
    CreateAudio,
    NotAVideo,
    /// Nem português nem inglês; o detalhe é o código do idioma que a voz parece ter.
    LanguageUnknown,
    /// A letra não encaixou na voz.
    NoNotes,
    /// As notas do editor não formam um `.txt`; o detalhe é o segundo, quando se sabe.
    BadNotes,
    /// A música está na fila de análise.
    SongBusy,
    /// A análise da voz parou.
    AnalysisFailed,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct AppError {
    pub problem: Problem,
    /// Para quem for investigar; não é frase para o cantor.
    pub detail: Option<String>,
}

impl Problem {
    pub(crate) fn with(self, detail: impl std::fmt::Display) -> AppError {
        AppError {
            problem: self,
            detail: Some(detail.to_string()),
        }
    }
}

impl From<Problem> for AppError {
    fn from(problem: Problem) -> Self {
        Self {
            problem,
            detail: None,
        }
    }
}
