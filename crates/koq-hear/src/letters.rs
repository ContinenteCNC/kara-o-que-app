use crate::net::{HearError, Model, Net, Place};
use koq_studio::align::{Emissions, FRAME_S, Vocab};
use koq_studio::criteria::Criteria;
use koq_studio::words::Lang;
use ort::value::TensorRef;
use std::collections::HashMap;
use std::path::Path;

/// Amostras por quadro da rede.
const HOP: usize = 320;
/// Borda que a rede pede para dar um quadro a cada [`HOP`].
const EDGES: (usize, usize) = (40, 400);

/// A rede que diz a chance de cada letra em cada instante.
pub struct Aligner {
    net: Net,
    vocab: Vocab,
}

impl Aligner {
    pub fn open(models: &Path, lang: Lang, place: Place) -> Result<Self, HearError> {
        let (model, graph, vocab): (_, &[u8], _) = match lang {
            Lang::English => (
                Model::English,
                include_bytes!("../graphs/wav2vec2-en.onnx.gz"),
                include_str!("../graphs/wav2vec2-en.json"),
            ),
            Lang::Portuguese => (
                Model::Portuguese,
                include_bytes!("../graphs/wav2vec2-pt.onnx.gz"),
                include_str!("../graphs/wav2vec2-pt.json"),
            ),
        };
        Ok(Self {
            net: Net::open(models, model, "graph.onnx", graph, place)?,
            vocab: symbols(vocab),
        })
    }

    pub fn place(&self) -> Place {
        self.net.place()
    }

    pub fn vocab(&self) -> &Vocab {
        &self.vocab
    }

    /// `voice`: mono a [`crate::RATE`]. `going` recebe a parte pronta (0 a 1) e devolve `false` para parar; aí o
    /// resultado é `None`.
    pub fn hear(
        &mut self,
        voice: &[f32],
        c: &Criteria,
        mut going: impl FnMut(f64) -> bool,
    ) -> Result<Option<Emissions>, HearError> {
        let voice = normal(voice, c.align_loud);
        let frames = voice.len() / HOP;
        let count = |s: f64| (s / FRAME_S).round() as usize;
        let (chunk, pad) = (count(c.align_chunk).max(1), count(c.align_pad));
        let mut out = Emissions::default();
        let mut at = 0;
        while at < frames {
            if !going(at as f64 / frames as f64) {
                return Ok(None);
            }
            let (from, end) = (at.saturating_sub(pad), (at + chunk).min(frames));
            let to = (at + chunk + pad).min(frames);
            let mut part = vec![0.0; EDGES.0];
            part.extend(&voice[from * HOP..to * HOP]);
            part.resize(part.len() + EDGES.1, 0.0);
            let (values, symbols) = match self.letters(&part) {
                Err(_) if self.net.give_up_gpu()? => self.letters(&part)?,
                other => other?,
            };
            out.symbols = symbols;
            out.values
                .extend(&values[(at - from) * symbols..(end - from) * symbols]);
            at = end;
        }
        Ok(Some(out))
    }

    fn letters(&mut self, part: &[f32]) -> Result<(Vec<f32>, usize), HearError> {
        let audio = TensorRef::from_array_view(([1, part.len()], part))?;
        let out = self.net.run(ort::inputs![audio])?;
        let (shape, values) = out[0].try_extract_tensor::<f32>()?;
        Ok((values.to_vec(), shape[2] as usize))
    }
}

fn symbols(json: &str) -> Vocab {
    let all: HashMap<String, usize> =
        serde_json::from_str(json).expect("vai no programa e os testes abrem");
    Vocab::new(all).expect("as duas redes têm os símbolos especiais")
}

/// Sem o nível constante e com o volume que a rede espera, medido só onde há voz.
fn normal(voice: &[f32], loud: f64) -> Vec<f32> {
    let peak = voice.iter().fold(0f32, |m, x| m.max(x.abs()));
    let n = voice.len().max(1) as f64;
    let mean = voice.iter().map(|x| f64::from(*x)).sum::<f64>() / n;
    let limit = f64::from(peak) * loud;
    let heard = || {
        voice
            .iter()
            .map(|x| f64::from(*x))
            .filter(|x| x.abs() > limit)
    };
    let count = heard().count().max(1) as f64;
    let centre = heard().sum::<f64>() / count;
    let spread = (heard().map(|x| (x - centre).powi(2)).sum::<f64>() / count).sqrt();
    let scale = |x: &f32| ((f64::from(*x) - mean) / (spread + 1e-7)) as f32;
    voice.iter().map(scale).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn volume_is_measured_where_there_is_voice() {
        let mut voice = vec![0.0; 1000];
        voice.extend([0.5, -0.5].repeat(500));
        let got = normal(&voice, 0.02);
        assert!(got[0] == 0.0 && (got[1000] - 1.0).abs() < 1e-5);
        assert_eq!(normal(&[0.0; 10], 0.02), [0.0; 10]);
        assert!(normal(&[], 0.02).is_empty());
    }

    #[test]
    fn both_vocabularies_open() {
        symbols(include_str!("../graphs/wav2vec2-en.json"));
        symbols(include_str!("../graphs/wav2vec2-pt.json"));
    }
}
