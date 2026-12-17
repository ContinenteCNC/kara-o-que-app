//! Andamento da separação, de duas formas:
//!
//! - medido: o UVR informa a porcentagem a cada bloco pronto, e o tempo que falta sai da velocidade
//!   dos últimos blocos;
//! - de reserva, quando só se sabe a etapa: pelo tempo que cada uma levou nas músicas anteriores com
//!   o mesmo modelo. Separar e salvar crescem com a duração da música.

use crate::{Report, Step};
use serde_json::{Map, Value};
use std::path::{Path, PathBuf};

const STEPS: [Step; 3] = [Step::LoadingModel, Step::Separating, Step::Saving];
/// Blocos que contam para a velocidade de agora.
const RECENT: usize = 10;

pub struct Pace {
    file: PathBuf,
    model: String,
    /// Duração da música (s).
    seconds: Option<f64>,
    /// Das músicas anteriores: carregar (s), separar e salvar (s por segundo de música).
    rate: Option<[f64; 3]>,
    stage: usize,
    /// Início da etapa atual.
    since: f64,
    took: [f64; 3],
    /// O UVR informa a porcentagem.
    live: bool,
    /// (instante, fração da separação) de cada bloco.
    blocks: Vec<(f64, f64)>,
}

impl Pace {
    /// `now` é um relógio qualquer, em segundos, o mesmo em todas as chamadas.
    pub fn new(cache: &Path, model: &str, seconds: Option<f64>, live: bool, now: f64) -> Self {
        let file = cache.join("uvr_speed.json");
        let rate = serde_json::from_value(read(&file)[model].clone()).ok();
        Self {
            file,
            model: model.to_owned(),
            seconds,
            rate: rate.filter(|r: &[f64; 3]| r.iter().all(|v| v.is_finite() && *v >= 0.0)),
            stage: 0,
            since: now,
            took: [0.0; 3],
            live,
            blocks: Vec::new(),
        }
    }

    /// Uma linha do console do UVR: diz quando a etapa muda.
    pub fn line(&mut self, line: &str, now: f64) {
        for (mark, stage) in [("Running inference", 1), ("Saving ", 2)] {
            if line.contains(mark) && stage > self.stage {
                self.took[self.stage] = now - self.since;
                (self.stage, self.since) = (stage, now);
            }
        }
    }

    /// Porcentagem informada pelo UVR: separar vai de 10 a 90, um passo por bloco.
    pub fn percent(&mut self, value: f64, now: f64) {
        let q = (value - 10.0) / 80.0;
        if self.stage != 1 || !(q > 0.0 && q <= 1.0) {
            return;
        }
        if self.blocks.last().is_some_and(|b| q <= b.1) {
            // Recomeçou: faltou memória na placa de vídeo.
            self.blocks.clear();
        }
        self.blocks.push((now, q));
    }

    pub fn report(&self, now: f64) -> Report {
        let (done, left) = if self.live {
            self.measured(now)
        } else {
            self.estimated(now)
        };
        Report {
            step: STEPS[self.stage],
            done,
            left: left.map(|s| s.max(0.0)),
        }
    }

    fn measured(&self, now: f64) -> (Option<f64>, Option<f64>) {
        let (Some(first), Some(&(t, q))) = (self.blocks.first(), self.blocks.last()) else {
            return (None, None);
        };
        let saving = self.rate.map_or(0.04, |r| r[2]) * self.seconds.unwrap_or(240.0);
        if self.stage != 1 {
            return (Some(0.95), Some(saving - (now - self.since)));
        }
        let done = Some(0.05 + 0.9 * q);
        let (t1, q1) = self.blocks[self.blocks.len().saturating_sub(RECENT + 1)];
        if q == q1 {
            // O 1º bloco inclui a preparação: não serve para prever.
            return (done, None);
        }
        let pace = (t - t1) / (q - q1);
        // Entre dois blocos o tempo segue descendo.
        let blocks = (1.0 - q) * pace - (now - t).min(first.1 * pace);
        (done, Some(saving + blocks.max(0.0)))
    }

    fn estimated(&self, now: f64) -> (Option<f64>, Option<f64>) {
        let (Some(rate), Some(seconds)) = (self.rate, self.seconds) else {
            return (None, None);
        };
        let all = [rate[0], rate[1] * seconds, rate[2] * seconds].map(|s| s.max(0.1));
        let total: f64 = all.iter().sum();
        let (this, mut t) = (all[self.stage], now - self.since);
        if t > 0.9 * this {
            // Passou do previsto: vai cada vez mais devagar, sem parar.
            t = this * (1.0 - 0.1 * (-(t - 0.9 * this) / (0.1 * this)).exp());
        }
        let before: f64 = all[..self.stage].iter().sum();
        let done = ((before + t) / total).min(0.99);
        (Some(done), Some(total * (1.0 - done)))
    }

    /// Terminou bem: guarda a velocidade, em média com a anterior.
    pub fn save(&mut self, now: f64) {
        self.took[self.stage] = now - self.since;
        let Some(seconds) = self.seconds.filter(|s| self.stage == 2 && *s > 0.0) else {
            return;
        };
        let [load, split, save] = self.took;
        let mut new = [load, split / seconds, save / seconds];
        if let Some(old) = self.rate {
            new = std::array::from_fn(|i| (new[i] + old[i]) / 2.0);
        }
        let mut all = match read(&self.file) {
            Value::Object(all) => all,
            _ => Map::new(),
        };
        all.insert(self.model.clone(), new.to_vec().into());
        if let Some(dir) = self.file.parent() {
            let _ = std::fs::create_dir_all(dir);
        }
        // Se não der para guardar, só se perde a previsão.
        let _ = std::fs::write(&self.file, Value::Object(all).to_string());
    }
}

fn read(file: &Path) -> Value {
    let bytes = std::fs::read(file).unwrap_or_default();
    serde_json::from_slice(&bytes).unwrap_or_default()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::testing::Folder;

    /// Uma separação de mentira; devolve as frações mostradas.
    fn song(dir: &Path, seconds: f64, slow: f64) -> Vec<Option<f64>> {
        let mut now = 0.0;
        let mut p = Pace::new(dir, "mdx|X", Some(seconds), false, now);
        let mut out = Vec::new();
        for (line, takes) in [
            ("", 10.0),
            ("File 1/1 Running inference...", 0.5 * seconds),
            ("File 1/1 Saving Instrumental stem...", 0.05 * seconds),
            ("File 1/1 Saving Vocals stem...", 0.05 * seconds),
        ] {
            p.line(line, now);
            for _ in 0..(takes * slow * 10.0) as usize {
                now += 0.1;
                out.push(p.report(now).done);
            }
        }
        p.save(now);
        out
    }

    #[test]
    fn estimates_after_the_first_song() {
        let d = Folder::new("pace");
        assert!(song(&d.0, 200.0, 1.0).iter().all(Option::is_none));
        let shown = song(&d.0, 100.0, 1.0);
        assert!(shown.is_sorted());
        assert!((shown[shown.len() / 2].unwrap() - 0.5).abs() < 0.05);
        let last = shown.last().unwrap().unwrap();
        assert!(last > 0.9 && last <= 0.99);
        // Computador ocupado, 3 vezes mais lento: continua andando, sem passar do fim.
        let shown = song(&d.0, 100.0, 3.0);
        assert!(shown.is_sorted() && shown.last().unwrap().unwrap() <= 0.99);
        std::fs::write(d.0.join("uvr_speed.json"), "{").unwrap();
        assert!(song(&d.0, 100.0, 1.0)[0].is_none());
    }

    #[test]
    fn measures_the_real_progress() {
        let d = Folder::new("pace-live");
        // 20 blocos de 30 s, só com o processador; o 1º leva 45 s.
        let mut now = 8.0;
        let mut p = Pace::new(&d.0, "mdx|X", Some(240.0), true, 0.0);
        p.line("File 1/1 Running inference...", now);
        assert_eq!(p.report(now).done, None);
        let end = now + 45.0 + 19.0 * 30.0 + 0.04 * 240.0;
        for n in 1..=20 {
            for _ in 0..if n == 1 { 45 } else { 30 } {
                now += 1.0;
                if n > 2 {
                    let left = p.report(now).left.unwrap();
                    assert!((left - (end - now)).abs() < 1.5, "{left} {}", end - now);
                }
            }
            p.percent(10.0 + 80.0 * f64::from(n) / 20.0, now);
            let done = p.report(now).done.unwrap();
            assert!((done - (0.05 + 0.9 * f64::from(n) / 20.0)).abs() < 1e-9);
        }
        p.line("File 1/1 Saving Vocals stem...", now);
        assert_eq!(p.report(now).done, Some(0.95));
    }

    #[test]
    fn follows_a_computer_that_slows_down() {
        let d = Folder::new("pace-slow");
        let mut p = Pace::new(&d.0, "mdx|X", Some(240.0), true, 0.0);
        p.line("Running inference", 0.0);
        let mut now = 0.0;
        for n in 1..=17 {
            now += if n < 6 { 10.0 } else { 30.0 };
            p.percent(10.0 + 80.0 * f64::from(n) / 20.0, now);
        }
        // Faltam 3 blocos de 30 s: os rápidos do começo já não contam.
        assert!((p.report(now).left.unwrap() - 99.6).abs() < 0.1);
        // Voltou ao começo.
        p.percent(14.0, now);
        assert_eq!(p.report(now).left, None);
    }
}
