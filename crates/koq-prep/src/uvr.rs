//! Separação da voz com o Ultimate Vocal Remover 6, que o usuário instala à parte.

use crate::pace::Pace;
use crate::run::run;
use crate::{PrepError, Progress, Report, Step, fetch};
use koq_store::config::Config;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::AtomicBool;
use std::time::Instant;

/// Página oficial, para quem ainda não tem o UVR.
pub const PAGE: &str = "https://github.com/Anjok07/ultimatevocalremovergui/releases/latest";

const MODEL_URL: &str =
    "https://huggingface.co/KimberleyJSN/melbandroformer/resolve/main/MelBandRoformer.ckpt";
const MODEL_SHA256: &str = "87201f4d31afb5bc79993230fc49446918425574db48c01c405e44f365c7559e";
const MODEL_BYTES: u64 = 913_106_900;
const MODEL_FILE: &str = "MDX_Net_Models/MelBandRoformer.ckpt";

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Method {
    Mdx,
    Vr,
}

impl Method {
    fn name(self) -> &'static str {
        match self {
            Self::Mdx => "mdx",
            Self::Vr => "vr",
        }
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Model {
    pub method: Method,
    pub name: String,
}

impl Default for Model {
    fn default() -> Self {
        Self {
            method: Method::Mdx,
            name: "MB-Roformer-Kim".into(),
        }
    }
}

impl Model {
    /// O escolhido no `config.json`, senão o padrão.
    pub fn chosen(config: &Config) -> Self {
        let method: String = config.get("uvr", "method").unwrap_or_default();
        let method = [Method::Mdx, Method::Vr]
            .into_iter()
            .find(|m| m.name() == method);
        match (method, config.get::<String>("uvr", "model")) {
            (Some(method), Some(name)) if !name.is_empty() => Self { method, name },
            _ => Self::default(),
        }
    }

    pub fn choose(&self, config: &mut Config) -> koq_store::Result<()> {
        config.set("uvr", "method", self.method.name())?;
        config.set("uvr", "model", &self.name)
    }
}

/// Onde está o UVR e onde ficam os nossos dados.
#[derive(Clone, Debug)]
pub struct Uvr {
    pub dir: PathBuf,
    /// Pasta de dados do programa.
    pub data: PathBuf,
}

impl Uvr {
    fn models(&self) -> PathBuf {
        self.dir.join("models")
    }

    /// Só é usada quando a pasta de modelos do UVR não aceita escrita.
    fn own_models(&self) -> PathBuf {
        self.data.join("models")
    }

    /// Dados do UVR quando nós o chamamos: não mexe nas configurações do usuário.
    fn own_data(&self) -> PathBuf {
        self.data.join("uvr")
    }

    /// O modelo escolhido é o padrão e ainda não foi baixado?
    pub fn model_missing(&self, model: &Model) -> bool {
        *model == Model::default() && !has_model(&self.models()) && !has_model(&self.own_models())
    }

    /// Pasta de modelos a usar; `None` = a do próprio UVR.
    fn models_for(&self, model: &Model) -> Option<PathBuf> {
        let own = self.own_models();
        (*model == Model::default() && !has_model(&self.models()) && has_model(&own)).then_some(own)
    }

    /// Baixa o modelo padrão (913 MB, licença MIT) do repositório do autor, na pasta do UVR: assim
    /// serve também dentro dele.
    pub(crate) fn install_model(
        &self,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<(), PrepError> {
        let base = if can_write(&self.models()) {
            self.models()
        } else {
            self.own_models()
        };
        let target = base.join(MODEL_FILE);
        let mut part = target.clone().into_os_string();
        part.push(".kara-o-que-part");
        let part = PathBuf::from(part);
        if let Some(dir) = target.parent() {
            std::fs::create_dir_all(dir)?;
        }
        let have = std::fs::metadata(&part).map_or(0, |m| m.len());
        let need = MODEL_BYTES.saturating_sub(have) + (200 << 20);
        if koq_platform::free_space(&base).is_some_and(|free| free < need) {
            return Err(PrepError::DiskFull(base.to_string_lossy().into_owned()));
        }
        progress(Report::new(Step::Model, None));
        let at = |f| progress(Report::new(Step::Model, Some(f)));
        fetch::file(MODEL_URL, &part, MODEL_SHA256, &at, cancel)?;
        Ok(std::fs::rename(part, target)?)
    }

    fn command(&self, models: Option<&Path>) -> Command {
        let mut c = Command::new(self.dir.join("UVR_CLI.exe"));
        c.arg("--user-data-dir").arg(self.own_data());
        if let Some(models) = models {
            c.arg("--models-dir").arg(models);
        }
        c
    }

    /// Modelos instalados que separam a voz. O padrão aparece sempre: se faltar, é baixado.
    pub fn list_models(&self) -> Result<Vec<Model>, PrepError> {
        std::fs::create_dir_all(self.own_data())?;
        let mut lines = Vec::new();
        let mut command = self.command(None);
        command.arg("list-models");
        let never = AtomicBool::new(false);
        run(&mut command, &never, |l| lines.push(l.to_owned()), || {})?;
        let mut found = parse_models(&lines);
        if !found.contains(&Model::default()) {
            found.insert(0, Model::default());
        }
        Ok(found)
    }

    /// Separa `mix` em dois mp3 em `out`. Devolve (voz, instrumental).
    pub fn separate(
        &self,
        mix: &Path,
        out: &Path,
        model: &Model,
        progress: Progress,
        cancel: &AtomicBool,
    ) -> Result<(PathBuf, PathBuf), PrepError> {
        std::fs::create_dir_all(self.own_data())?;
        std::fs::create_dir_all(out)?;
        let clock = Instant::now();
        let now = || clock.elapsed().as_secs_f64();
        let cache = self.data.join("cache");
        let key = format!("{}|{}", model.method.name(), model.name);
        let seconds = koq_media::decode::duration(mix);
        let new_pace = |live| Pace::new(&cache, &key, seconds, live, now());
        let live = self.separate_live(mix, out, model, progress, cancel, new_pace(true), &now)?;
        let mut pace = match live {
            Some(pace) => pace,
            None => {
                let mut pace = new_pace(false);
                self.separate_cli(mix, out, model, progress, cancel, &mut pace, &now)?;
                pace
            }
        };
        let ending = |stem: &str| {
            let files = std::fs::read_dir(out).into_iter().flatten().flatten();
            let end = format!("_({stem}).mp3");
            files
                .map(|f| f.path())
                .find(|p| p.to_string_lossy().to_lowercase().ends_with(&end))
        };
        match (ending("vocals"), ending("instrumental")) {
            (Some(vocals), Some(instrumental)) => {
                pace.save(now());
                Ok((vocals, instrumental))
            }
            _ => Err(PrepError::NoStems(model.name.clone())),
        }
    }

    /// Com o progresso real. `None` = este UVR não dá essa informação, e nada foi separado.
    #[cfg(windows)]
    #[expect(clippy::too_many_arguments)]
    fn separate_live(
        &self,
        mix: &Path,
        out: &Path,
        model: &Model,
        progress: Progress,
        cancel: &AtomicBool,
        mut pace: Pace,
        now: &dyn Fn() -> f64,
    ) -> Result<Option<Pace>, PrepError> {
        use crate::live::{self, Event, Failure};
        if !live::usable(&self.dir) {
            return Ok(None);
        }
        let mut on = |event: Event| match event {
            Event::Line(l) => pace.line(l, now()),
            Event::Percent(p) => pace.percent(p, now()),
            Event::Tick => progress(pace.report(now())),
        };
        let models = self.models_for(model);
        let (models, data) = (models.as_deref(), self.own_data());
        match live::separate(&self.dir, &data, models, mix, out, model, cancel, &mut on) {
            Ok(()) => Ok(Some(pace)),
            Err(Failure::Unavailable) => Ok(None),
            Err(Failure::Failed(why)) => {
                Err(PrepError::Separation(why.chars().take(200).collect()))
            }
            Err(Failure::Cancelled) => Err(PrepError::Cancelled),
        }
    }

    #[cfg(not(windows))]
    #[expect(clippy::too_many_arguments)]
    fn separate_live(
        &self,
        _: &Path,
        _: &Path,
        _: &Model,
        _: Progress,
        _: &AtomicBool,
        _: Pace,
        _: &dyn Fn() -> f64,
    ) -> Result<Option<Pace>, PrepError> {
        Ok(None)
    }

    #[expect(clippy::too_many_arguments)]
    fn separate_cli(
        &self,
        mix: &Path,
        out: &Path,
        model: &Model,
        progress: Progress,
        cancel: &AtomicBool,
        pace: &mut Pace,
        now: &dyn Fn() -> f64,
    ) -> Result<(), PrepError> {
        let mut command = self.command(self.models_for(model).as_deref());
        command
            .args(["separate", "--method", model.method.name()])
            .args(["--model", &model.name, "--output"])
            .arg(out)
            .args(["--format", "MP3", "--defaults"])
            .arg(mix);
        let pace = std::cell::RefCell::new(pace);
        let end = run(
            &mut command,
            cancel,
            |l| pace.borrow_mut().line(l, now()),
            || progress(pace.borrow().report(now())),
        )?;
        if end.status.success() {
            Ok(())
        } else {
            Err(PrepError::Separation(end.error()))
        }
    }
}

fn has_model(folder: &Path) -> bool {
    std::fs::metadata(folder.join(MODEL_FILE)).is_ok_and(|m| m.len() == MODEL_BYTES)
}

/// Dá para gravar o modelo aqui? O UVR pode estar em Program Files.
fn can_write(models: &Path) -> bool {
    let target = models.join(MODEL_FILE);
    let Some(dir) = target.parent() else {
        return false;
    };
    let test = dir.join(".kara-o-que-teste");
    let written = std::fs::create_dir_all(dir).and_then(|()| std::fs::write(&test, ""));
    let _ = std::fs::remove_file(test);
    written.is_ok()
}

/// Saída de `UVR_CLI list-models`. Demucs separa em 4 faixas e não serve; os que só limpam o áudio
/// também não.
fn parse_models(lines: &[String]) -> Vec<Model> {
    let (mut out, mut method) = (Vec::new(), None);
    for line in lines {
        if let Some(name) = line.strip_prefix("  ") {
            // "  Nome  [known]"
            let name = match name.rsplit_once(" [") {
                Some((name, mark)) if mark.ends_with(']') => name,
                _ => name,
            };
            let name = name.trim();
            let plain = name.to_lowercase().replace("de-", "de");
            let cleans = ["deecho", "denoise", "dereverb"];
            if let Some(method) = method
                && !name.is_empty()
                && !cleans.iter().any(|c| plain.contains(c))
            {
                out.push(Model {
                    method,
                    name: name.to_owned(),
                });
            }
        } else if let Some((group, _)) = line.split_once(" (") {
            method = match group {
                "MDX-Net" => Some(Method::Mdx),
                "VR Arc" => Some(Method::Vr),
                _ => None,
            };
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::testing::Folder;

    #[test]
    fn lists_only_what_separates_the_voice() {
        let text = "VR Arc (2):\n  5_HP-Karaoke-UVR  [known]\n  UVR-DeNoise-Lite  [known]\n\
                    MDX-Net (2):\n  MB-Roformer-Kim  [known]\n  UVR-MDX-NET Inst HQ 5  [known]\n\
                    \x20 Reverb_HQ De-Reverb\nDemucs (1):\n  htdemucs";
        let lines: Vec<String> = text.lines().map(str::to_owned).collect();
        let got = parse_models(&lines);
        let got: Vec<_> = got.iter().map(|m| (m.method.name(), &*m.name)).collect();
        let want = [
            ("vr", "5_HP-Karaoke-UVR"),
            ("mdx", "MB-Roformer-Kim"),
            ("mdx", "UVR-MDX-NET Inst HQ 5"),
        ];
        assert_eq!(got, want);
    }

    #[test]
    fn remembers_the_chosen_model() {
        let d = Folder::new("model");
        let mut config = Config::open(&d.0.join("config.json"));
        assert_eq!(Model::chosen(&config), Model::default());
        let other = Model {
            method: Method::Vr,
            name: "X".into(),
        };
        other.choose(&mut config).unwrap();
        assert_eq!(Model::chosen(&config), other);
    }

    #[test]
    fn finds_the_default_model_in_either_folder() {
        let d = Folder::new("models");
        let uvr = Uvr {
            dir: d.0.join("uvr"),
            data: d.0.join("dados"),
        };
        let (kim, other) = (
            Model::default(),
            Model {
                method: Method::Mdx,
                name: "Outro".into(),
            },
        );
        assert!(uvr.model_missing(&kim) && !uvr.model_missing(&other));
        for (base, used) in [
            (uvr.own_models(), Some(uvr.own_models())),
            (uvr.models(), None),
        ] {
            assert!(can_write(&base));
            let file = std::fs::File::create(base.join(MODEL_FILE)).unwrap();
            file.set_len(MODEL_BYTES).unwrap();
            assert!(!uvr.model_missing(&kim));
            assert_eq!(uvr.models_for(&kim), used);
            assert_eq!(uvr.models_for(&other), None);
        }
        // Um arquivo no lugar da pasta: não aceita escrita.
        std::fs::write(d.0.join("x"), "").unwrap();
        assert!(!can_write(&d.0.join("x")));
    }
}
