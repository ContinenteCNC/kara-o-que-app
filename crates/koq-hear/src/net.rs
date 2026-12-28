use flate2::read::GzDecoder;
use ort::environment::Environment;
use ort::ep::{DirectML, directml::PerformancePreference};
use ort::memory::MemoryInfo;
use ort::session::{IoBinding, Session, SessionInputs, SessionOutputs};
use std::io::Read;
use std::path::{Path, PathBuf};
use std::sync::OnceLock;

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum HearError {
    /// O arquivo do modelo não está na pasta.
    Missing(Model),
    /// A rede não abriu ou parou no meio, na placa e no processador.
    Failed(String),
}

impl std::fmt::Display for HearError {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        match self {
            Self::Missing(m) => write!(f, "falta o modelo {}", m.folder()),
            Self::Failed(why) => f.write_str(why),
        }
    }
}

impl std::error::Error for HearError {}

impl<T> From<ort::Error<T>> for HearError {
    fn from(e: ort::Error<T>) -> Self {
        Self::Failed(e.to_string())
    }
}

/// Os arquivos que o programa baixa, como os autores publicaram.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Model {
    /// facebook/wav2vec2-large-960h-lv60-self (Apache-2.0).
    English,
    /// jonatasgrosman/wav2vec2-large-xlsr-53-portuguese (Apache-2.0).
    Portuguese,
    /// openai/whisper-large-v3-turbo (MIT).
    Whisper,
}

impl Model {
    pub const ALL: [Self; 3] = [Self::English, Self::Portuguese, Self::Whisper];

    pub fn folder(self) -> &'static str {
        match self {
            Self::English => "wav2vec2-en",
            Self::Portuguese => "wav2vec2-pt",
            Self::Whisper => "whisper-large-v3-turbo",
        }
    }

    /// O nome que o autor deu: é o que os grafos procuram ao lado deles.
    pub fn file(self) -> &'static str {
        match self {
            Self::English | Self::Portuguese => "pytorch_model.bin",
            Self::Whisper => "model.safetensors",
        }
    }

    /// Versão fixa: os lugares dos pesos só valem para ela.
    pub fn url(self) -> &'static str {
        match self {
            Self::English => {
                "https://huggingface.co/facebook/wav2vec2-large-960h-lv60-self/resolve/54074b1c16f4de6a5ad59affb4caa8f2ea03a119/pytorch_model.bin"
            }
            Self::Portuguese => {
                "https://huggingface.co/jonatasgrosman/wav2vec2-large-xlsr-53-portuguese/resolve/634ac655299bcdc46c83bc01da9bab52d2987e4f/pytorch_model.bin"
            }
            Self::Whisper => {
                "https://huggingface.co/openai/whisper-large-v3-turbo/resolve/41f01f3fe87f28c78e2fbf8b568835947dd65ed9/model.safetensors"
            }
        }
    }

    pub fn bytes(self) -> u64 {
        match self {
            Self::English => 1_262_055_246,
            Self::Portuguese => 1_262_122_456,
            Self::Whisper => 1_617_824_864,
        }
    }

    pub fn sha256(self) -> &'static str {
        match self {
            Self::English => "00b604cf4d28e86559e8adaeb3a186daa89dc37f5ab216771a0a15a26db0de9f",
            Self::Portuguese => "c244caf8395a0c333bdc877e7b62ce5efea12ad8cfec0851c0fe6efb844b834e",
            Self::Whisper => "542566a422ae4f3fd23f1ba11add198fca01bbf82e66e6a2857b3f608b1eb9d1",
        }
    }

    pub fn path(self, models: &Path) -> PathBuf {
        models.join(self.folder()).join(self.file())
    }

    /// Só o tamanho: o SHA-256 é conferido uma vez, ao baixar.
    pub fn ready(self, models: &Path) -> bool {
        std::fs::metadata(self.path(models)).is_ok_and(|m| m.len() == self.bytes())
    }
}

/// Onde a rede está rodando.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Place {
    Gpu,
    Cpu,
}

fn environment() -> Result<&'static Environment, HearError> {
    static ENV: OnceLock<Result<Environment, HearError>> = OnceLock::new();
    ENV.get_or_init(|| Ok(ort::init().with_telemetry(false).build()?))
        .as_ref()
        .map_err(Clone::clone)
}

pub fn unzip(gz: &[u8]) -> Vec<u8> {
    let mut out = Vec::new();
    GzDecoder::new(gz)
        .read_to_end(&mut out)
        .expect("vai no programa e os testes abrem");
    out
}

/// Uma rede aberta, na placa de vídeo se der.
pub struct Net {
    session: Session,
    graph: PathBuf,
    place: Place,
}

impl Net {
    /// `name`: arquivo do grafo, gravado ao lado dos pesos (é a partir dele que o ONNX Runtime os acha).
    pub fn open(
        models: &Path,
        model: Model,
        name: &str,
        graph: &[u8],
        place: Place,
    ) -> Result<Self, HearError> {
        if !model.ready(models) {
            return Err(HearError::Missing(model));
        }
        let path = models.join(model.folder()).join(name);
        let bytes = unzip(graph);
        if std::fs::read(&path).ok().as_ref() != Some(&bytes) {
            std::fs::write(&path, &bytes).map_err(|e| HearError::Failed(e.to_string()))?;
        }
        if place == Place::Gpu
            && let Ok(session) = session(&path, Place::Gpu)
        {
            return Ok(Self {
                session,
                graph: path,
                place: Place::Gpu,
            });
        }
        Ok(Self {
            session: session(&path, Place::Cpu)?,
            graph: path,
            place: Place::Cpu,
        })
    }

    pub fn place(&self) -> Place {
        self.place
    }

    pub fn run<'i, 'v: 'i, const N: usize>(
        &mut self,
        inputs: impl Into<SessionInputs<'i, 'v, N>>,
    ) -> Result<SessionOutputs<'_>, HearError> {
        Ok(self.session.run(inputs)?)
    }

    /// Entradas que ficam na placa entre uma chamada e outra.
    pub fn binding(&self) -> Result<IoBinding, HearError> {
        Ok(self.session.create_binding()?)
    }

    /// Roda com o que está em `bound`. As saídas são sempre novas: sem isso o ONNX Runtime reusa a memória das anteriores.
    pub fn run_bound<'a>(
        &'a mut self,
        bound: &'a mut IoBinding,
    ) -> Result<SessionOutputs<'a>, HearError> {
        bound.clear_outputs();
        for out in self.session.outputs() {
            bound.bind_output_to_device(out.name(), &MemoryInfo::default())?;
        }
        Ok(self.session.run_binding(bound)?)
    }

    /// A placa parou no meio (sem memória, por exemplo): abre de novo no processador. `false` = já estava nele.
    pub fn give_up_gpu(&mut self) -> Result<bool, HearError> {
        if self.place == Place::Cpu {
            return Ok(false);
        }
        self.session = session(&self.graph, Place::Cpu)?;
        self.place = Place::Cpu;
        Ok(true)
    }
}

fn session(graph: &Path, place: Place) -> Result<Session, HearError> {
    let mut builder = Session::builder(environment()?)?;
    if place == Place::Gpu {
        let gpu =
            DirectML::default().with_performance_preference(PerformancePreference::HighPerformance);
        // O DirectML exige as duas primeiras.
        builder = builder
            .with_memory_pattern(false)?
            .with_parallel_execution(false)?
            .with_execution_providers([gpu.build().error_on_failure()])?;
    }
    Ok(builder.commit_from_file(graph)?)
}
