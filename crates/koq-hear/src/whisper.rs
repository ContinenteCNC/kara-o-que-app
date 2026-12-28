use crate::RATE;
use crate::mel::{BANDS, FRAMES, log_mel};
use crate::net::{HearError, Model, Net, Place, unzip};
use half::f16;
use koq_studio::criteria::Criteria;
use koq_studio::order::{Heard, phrases};
use ort::session::IoBinding;
use ort::value::Tensor;
use serde::Deserialize;
use std::path::Path;

/// Camadas do decoder.
const LAYERS: usize = 4;
const HEADS: usize = 20;
/// Segundos entre duas marcas de tempo do Whisper.
const TICK_S: f64 = 0.02;
/// Quadros de mel por marca de tempo.
const TICK_FRAMES: usize = 2;
/// Só um teto: o Whisper às vezes entra em laço.
const MAX_TOKENS: usize = 400;

/// Números especiais do vocabulário.
#[derive(Deserialize)]
struct Info {
    end: usize,
    start: usize,
    transcribe: usize,
    no_times: usize,
    max_first: usize,
    first_lang: usize,
    langs: Vec<String>,
    suppress: Vec<usize>,
    suppress_first: Vec<usize>,
}

struct Symbols {
    info: Info,
    /// Os bytes de cada símbolo de texto.
    texts: Vec<Vec<u8>>,
}

impl Symbols {
    fn new() -> Self {
        let all = unzip(include_bytes!("../graphs/whisper-symbols.gz"));
        let mut lines = all.split(|b| *b == b'\n');
        let info = serde_json::from_slice(lines.next().unwrap_or_default());
        Self {
            info: info.expect("vai no programa e os testes abrem"),
            texts: lines.map(base64).collect(),
        }
    }

    /// Primeiro símbolo de tempo (0,00 s).
    fn times(&self) -> usize {
        self.info.no_times + 1
    }

    fn text(&self, tokens: &[usize]) -> String {
        let bytes: Vec<u8> = tokens
            .iter()
            .filter_map(|t| self.texts.get(*t))
            .flatten()
            .copied()
            .collect();
        String::from_utf8_lossy(&bytes).trim().to_owned()
    }

    /// O próximo símbolo, com as regras do Whisper: tempos aos pares e sem voltar atrás.
    fn next(&self, said: &[usize], notes: &mut [f32]) -> usize {
        let (times, end) = (self.times(), self.info.end);
        let mut forbid = |range: std::ops::Range<usize>| {
            notes[range].fill(f32::NEG_INFINITY);
        };
        for t in &self.info.suppress {
            forbid(*t..t + 1);
        }
        forbid(self.info.no_times..times);
        let is_time = |t: &usize| *t >= times;
        let last = said.last().is_some_and(is_time);
        let before = said.len() < 2 || is_time(&said[said.len() - 2]);
        let size = times + 1501;
        if last && before {
            forbid(times..size);
        } else if last {
            forbid(0..end);
        }
        if let Some(t) = said.iter().rfind(|t| is_time(t)) {
            forbid(times..if last && !before { *t } else { t + 1 });
        }
        if said.is_empty() {
            for t in &self.info.suppress_first {
                forbid(*t..t + 1);
            }
            forbid(0..times);
            forbid(times + self.info.max_first + 1..size);
        }
        // Se um tempo qualquer é mais provável que o melhor texto, sai um tempo.
        let best = |r: &[f32]| r.iter().copied().fold(f32::NEG_INFINITY, f32::max);
        let (texts, clock) = notes.split_at(times);
        let top = best(clock);
        let sum: f32 = clock.iter().map(|x| (x - top).exp()).sum();
        let from = if top.is_finite() && top + sum.ln() > best(texts) {
            times
        } else {
            0
        };
        let more = |a: usize, b: usize| if notes[b] > notes[a] { b } else { a };
        (from..notes.len()).reduce(more).unwrap_or(end)
    }
}

fn base64(line: &[u8]) -> Vec<u8> {
    let digit = |c: &u8| match c {
        b'A'..=b'Z' => Some(c - b'A'),
        b'a'..=b'z' => Some(c - b'a' + 26),
        b'0'..=b'9' => Some(c - b'0' + 52),
        b'+' => Some(62),
        b'/' => Some(63),
        _ => None,
    };
    let (mut out, mut bits, mut count) = (Vec::new(), 0u32, 0);
    for d in line.iter().filter_map(digit) {
        bits = bits << 6 | u32::from(d);
        count += 6;
        if count >= 8 {
            count -= 8;
            out.push((bits >> count) as u8);
        }
    }
    out
}

/// Quando a rede entra em laço ("la la la..." sem fim), saem mais palavras do que alguém canta nesse tempo.
fn believable(text: &str, seconds: f64) -> String {
    const PER_SECOND: f64 = 8.0;
    let most = (seconds * PER_SECOND).ceil().max(4.0) as usize;
    let mut words = text.split_inclusive(' ');
    let kept: String = words.by_ref().take(most).collect();
    kept.trim_end().to_owned()
}

/// O que foi cantado, em que ordem, e o idioma. Erra palavras: serve para achar a ordem da letra, não para escrevê-la.
pub struct Whisper {
    encoder: Net,
    decoder: Net,
    symbols: Symbols,
}

/// Início, fim (se o Whisper disse) e texto.
type Part = (f64, Option<f64>, String);

impl Whisper {
    pub fn open(models: &Path, place: Place) -> Result<Self, HearError> {
        let encoder = include_bytes!("../graphs/whisper-encoder.onnx.gz");
        let decoder = include_bytes!("../graphs/whisper-decoder.onnx.gz");
        let encoder = Net::open(models, Model::Whisper, "encoder.onnx", encoder, place)?;
        let decoder = Net::open(
            models,
            Model::Whisper,
            "decoder.onnx",
            decoder,
            encoder.place(),
        )?;
        Ok(Self {
            encoder,
            decoder,
            symbols: Symbols::new(),
        })
    }

    pub fn place(&self) -> Place {
        self.encoder.place()
    }

    /// Código do idioma cantado ("pt") e a certeza, de 0 a 1, pelos `parts` trechos mais longos. `None` = sem voz.
    pub fn language(
        &mut self,
        voice: &[f32],
        parts: usize,
        c: &Criteria,
    ) -> Result<Option<(String, f64)>, HearError> {
        let mut found = phrases(voice, c);
        found.sort_by(|a, b| (b.1 - b.0).total_cmp(&(a.1 - a.0)));
        found.truncate(parts);
        let langs = self.symbols.info.first_lang..;
        let langs = langs.start..langs.start + self.symbols.info.langs.len();
        let mut sum = vec![0.0f64; langs.len()];
        for (a, b) in &found {
            let start = [self.symbols.info.start];
            let notes = self.saying(&log_mel(cut(voice, *a, *b)), |w, sound| {
                w.step(&start, 0, sound)
            })?;
            for (s, x) in sum.iter_mut().zip(log_softmax(&notes[langs.clone()])) {
                *s += x / found.len() as f64;
            }
        }
        let chance = log_softmax(&sum.iter().map(|x| *x as f32).collect::<Vec<_>>());
        let best = (0..chance.len()).max_by(|a, b| chance[*a].total_cmp(&chance[*b]));
        Ok(best
            .filter(|_| !found.is_empty())
            .map(|i| (self.symbols.info.langs[i].clone(), chance[i].exp())))
    }

    /// Trechos cantados com os seus tempos. `going` recebe a parte pronta (0 a 1) e devolve `false` para parar; aí o
    /// resultado é `None`.
    pub fn transcribe(
        &mut self,
        voice: &[f32],
        lang: &str,
        c: &Criteria,
        mut going: impl FnMut(f64) -> bool,
    ) -> Result<Option<Vec<Heard>>, HearError> {
        let mut out = Vec::new();
        let total = voice.len() as f64 / f64::from(RATE);
        for (a, b) in phrases(voice, c) {
            if !going(a / total) {
                return Ok(None);
            }
            let mel = log_mel(cut(voice, a, b));
            let mut from = 0;
            // Quando o Whisper para no meio, o resto do trecho é ouvido de novo a partir dali.
            while from < FRAMES && from as f64 * 0.01 < b - a {
                let said = self.say(&shifted(&mel, from), lang)?;
                let (parts, next) = self.split(&said);
                let at = a + from as f64 * 0.01;
                for (t0, t1, text) in parts {
                    let end = t1.map_or(b, |t| b.min(at + t));
                    out.push(Heard {
                        start: at + t0,
                        end,
                        text: believable(&text, end - at - t0),
                    });
                }
                match next {
                    Some(n) if n > 0 => from += n,
                    _ => break,
                }
            }
        }
        Ok(Some(out))
    }

    /// Os símbolos de um pedaço de 30 s, sem o fim.
    fn say(&mut self, mel: &[f32], lang: &str) -> Result<Vec<usize>, HearError> {
        let info = &self.symbols.info;
        let lang = info.langs.iter().position(|l| l == lang).unwrap_or(0);
        let prompt = [info.start, info.first_lang + lang, info.transcribe];
        self.saying(mel, |w, sound| {
            let mut said: Vec<usize> = Vec::new();
            let mut ids = prompt.to_vec();
            let mut count = 0;
            while said.len() < MAX_TOKENS {
                let mut notes = w.step(&ids, count, sound)?;
                count += ids.len();
                let token = w.symbols.next(&said, &mut notes);
                if token == w.symbols.info.end {
                    break;
                }
                said.push(token);
                ids = vec![token];
            }
            Ok(said)
        })
    }

    /// Ouve o pedaço e chama `then` com o que o decoder precisa; se a placa falhar, tudo de novo no processador.
    fn saying<T>(
        &mut self,
        mel: &[f32],
        then: impl Fn(&mut Self, &mut IoBinding) -> Result<T, HearError>,
    ) -> Result<T, HearError> {
        let go = |w: &mut Self| {
            let mut sound = w.listen(mel)?;
            then(w, &mut sound)
        };
        match go(self) {
            Err(e) => {
                let (a, b) = (self.encoder.give_up_gpu()?, self.decoder.give_up_gpu()?);
                if a || b { go(self) } else { Err(e) }
            }
            ok => ok,
        }
    }

    /// O que o decoder precisa para começar: o som fica na placa, para não ser copiado a cada símbolo.
    fn listen(&mut self, mel: &[f32]) -> Result<IoBinding, HearError> {
        let mel: Vec<f16> = mel.iter().map(|x| f16::from_f32(*x)).collect();
        let mel = Tensor::from_array(([1, BANDS, FRAMES], mel))?;
        let out = self.encoder.run(ort::inputs![mel])?;
        let mut bound = self.decoder.binding()?;
        let nothing = Tensor::from_array(([1, HEADS, 0, 64], Vec::<f16>::new()))?;
        for i in 0..2 * LAYERS {
            let name = entry("cross", i);
            bound.bind_input(name.as_str(), &out[name.as_str()])?;
            bound.bind_input(entry("past", i), &nothing)?;
        }
        Ok(bound)
    }

    /// Dá ao decoder os símbolos novos (`past` já passaram) e recebe a nota de cada símbolo. A memória fica em `sound`.
    fn step(
        &mut self,
        ids: &[usize],
        past: usize,
        sound: &mut IoBinding,
    ) -> Result<Vec<f32>, HearError> {
        let ids: Vec<i64> = ids.iter().map(|i| *i as i64).collect();
        sound.bind_input("ids", &Tensor::from_array(([1, ids.len()], ids))?)?;
        sound.bind_input("past", &Tensor::from_array(([past], vec![0i64; past]))?)?;
        let mut out = self.decoder.run_bound(sound)?;
        let notes = out["logits"].try_extract_tensor::<f32>()?.1.to_vec();
        let new: Vec<_> = (0..2 * LAYERS)
            .map(|i| out.remove(entry("new", i)))
            .collect();
        drop(out);
        for (i, v) in new.iter().enumerate() {
            let v = v
                .as_ref()
                .ok_or_else(|| HearError::Failed("faltou uma saída da rede".into()))?;
            sound.bind_input(entry("past", i), v)?;
        }
        Ok(notes)
    }

    /// Separa a fala pelos tempos: [(início, fim, texto)] em segundos e, se o Whisper parou no meio, o quadro de onde
    /// continuar. Fala sem o tempo final só vale quando não há de onde continuar.
    fn split(&self, said: &[usize]) -> (Vec<Part>, Option<usize>) {
        let times = self.symbols.times();
        let tick = |t: usize| (t - times) as f64 * TICK_S;
        let pairs = said.windows(2).any(|w| w[0] >= times && w[1] >= times);
        let ends_with_text = said.last().is_some_and(|t| *t < times);
        let ends_in_pair = said.len() > 1 && said[said.len() - 2..].iter().all(|t| *t >= times);
        let mut next = None;
        if pairs && (ends_with_text || ends_in_pair) {
            let last = said.iter().rfind(|t| **t >= times);
            next = last.map(|t| (t - times) * TICK_FRAMES);
        }
        let (mut out, mut start, mut text) = (Vec::new(), 0.0, Vec::new());
        for t in said {
            if *t < times {
                text.push(*t);
                continue;
            }
            let words = self.symbols.text(&text);
            if !words.is_empty() {
                out.push((start, Some(tick(*t)), words));
            }
            text.clear();
            start = tick(*t);
        }
        let words = self.symbols.text(&text);
        if next.is_none() && !words.is_empty() {
            out.push((start, None, words));
        }
        (out, next)
    }
}

/// Chaves e valores da atenção, na ordem k0, v0, k1, v1...
fn entry(name: &str, i: usize) -> String {
    format!("{name}_{}{}", if i % 2 == 0 { 'k' } else { 'v' }, i / 2)
}

fn cut(voice: &[f32], a: f64, b: f64) -> &[f32] {
    let at = |t: f64| ((t * f64::from(RATE)) as usize).min(voice.len());
    &voice[at(a)..at(b)]
}

/// O mel a partir do quadro `from`, com zeros no fim.
fn shifted(mel: &[f32], from: usize) -> Vec<f32> {
    let mut out = vec![0.0; mel.len()];
    for (new, old) in out.chunks_mut(FRAMES).zip(mel.chunks(FRAMES)) {
        new[..FRAMES - from].copy_from_slice(&old[from..]);
    }
    out
}

fn log_softmax(x: &[f32]) -> Vec<f64> {
    let top = x.iter().copied().fold(f32::NEG_INFINITY, f32::max);
    let sum: f64 = x.iter().map(|v| f64::from(v - top).exp()).sum();
    x.iter().map(|v| f64::from(v - top) - sum.ln()).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_loop_is_cut_and_fast_singing_is_not() {
        assert_eq!(believable(&"la ".repeat(200), 1.0), ["la"; 8].join(" "));
        assert_eq!(
            believable("tudo o que se canta num segundo", 1.0),
            "tudo o que se canta num segundo"
        );
    }

    #[test]
    fn the_vocabulary_opens() {
        let s = Symbols::new();
        assert_eq!((s.texts.len(), s.info.langs.len()), (s.info.end, 100));
        assert_eq!(s.text(&[2425, 11, 1002]), "Hello, world");
    }

    #[test]
    fn times_come_in_pairs_and_never_go_back() {
        let s = Symbols::new();
        let (t, size) = (s.times(), s.times() + 1501);
        let next = |said: &[usize], likes: &[(usize, f32)]| {
            let mut notes = vec![-30.0; size];
            for (i, v) in likes {
                notes[*i] = *v;
            }
            s.next(said, &mut notes)
        };
        // Começa sempre por um tempo, de até 1 s.
        assert_eq!(
            next(&[], &[(2425, 9.0), (t + 70, 8.0), (t + 5, 1.0)]),
            t + 5
        );
        // Depois do tempo que abre vem texto; depois do que fecha, outro tempo ou o fim.
        assert_eq!(next(&[t], &[(2425, 1.0), (t + 5, 9.0)]), 2425);
        let said = [t, 2425, t + 50];
        assert_eq!(next(&said, &[(2425, 9.0), (t + 50, 1.0)]), t + 50);
        assert_eq!(next(&said, &[(2425, 9.0), (s.info.end, 1.0)]), s.info.end);
        // Nunca antes do último.
        let said = [t, 2425, t + 50, t + 50, 2425];
        assert_eq!(next(&said, &[(t + 20, 9.0), (t + 60, 5.0)]), t + 60);
    }
}
