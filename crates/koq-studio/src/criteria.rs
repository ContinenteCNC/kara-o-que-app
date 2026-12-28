//! Critérios: todo número que muda o resultado mora aqui, com o padrão medido no Studio e a faixa que vale.
//!
//! Só vieram as regras que o Studio usava ligadas. As que ficaram desligadas depois de medidas (derivada, IQ no vibrato,
//! alinhamento elástico, travas da oitava, começar onde a voz volta...) não foram trazidas; os números estão no
//! `COMPONENTES.md` do Studio.

use serde::{Deserialize, Serialize};

/// O que é preciso refazer quando o valor muda.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Stage {
    /// Transcrever de novo.
    Lyrics,
    /// Analisar de novo.
    Notes,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Group {
    Order,
    Syllables,
    Align,
    Pitch,
    Edges,
    Height,
    Split,
    Vibrato,
    Repeats,
    Slides,
    Fill,
    Octave,
    File,
    Review,
}

/// Um critério como a tela mostra. Liga e desliga = 0 ou 1.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Item {
    pub key: &'static str,
    pub group: Group,
    pub stage: Stage,
    pub switch: bool,
    pub default: f64,
    pub min: f64,
    pub max: f64,
    pub step: f64,
}

trait Value: Copy {
    const SWITCH: bool;
    fn number(self) -> f64;
    fn of(v: f64) -> Self;
}

impl Value for f64 {
    const SWITCH: bool = false;
    fn number(self) -> f64 {
        self
    }
    fn of(v: f64) -> Self {
        v
    }
}

impl Value for usize {
    const SWITCH: bool = false;
    fn number(self) -> f64 {
        self as f64
    }
    fn of(v: f64) -> Self {
        v.round() as usize
    }
}

impl Value for bool {
    const SWITCH: bool = true;
    fn number(self) -> f64 {
        f64::from(u8::from(self))
    }
    fn of(v: f64) -> Self {
        v != 0.0
    }
}

macro_rules! criteria {
    ($($(#[$doc:meta])* $group:ident $stage:ident $name:ident: $type:ty = $default:expr, $min:expr, $max:expr, $step:expr;)*) => {
        /// Os valores em uso. O que faltar num arquivo antigo fica no padrão.
        #[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
        #[serde(default)]
        pub struct Criteria {
            $($(#[$doc])* pub $name: $type,)*
        }

        impl Default for Criteria {
            fn default() -> Self {
                Self { $($name: $default,)* }
            }
        }

        /// Todos, na ordem da tela.
        pub fn items() -> Vec<Item> {
            let standard = Criteria::default();
            vec![$(Item {
            key: stringify!($name),
            group: Group::$group,
            stage: Stage::$stage,
            switch: <$type as Value>::SWITCH,
            default: standard.$name.number(),
            min: $min,
            max: $max,
            step: $step,
            },)*]
        }

        impl Criteria {
            pub fn get(&self, key: &str) -> Option<f64> {
                match key {
                    $(stringify!($name) => Some(self.$name.number()),)*
                    _ => None,
                }
            }

            /// `false` = critério que não existe ou valor fora da faixa: nada muda.
            pub fn set(&mut self, key: &str, value: f64) -> bool {
                match key {
                    $(stringify!($name) if ($min..=$max).contains(&value) => self.$name = <$type>::of(value),)*
                    _ => return false,
                }
                true
            }
        }
    };
}

criteria! {
    /// Volume mínimo da voz ao cortar a gravação para a transcrição, em fração do volume típico.
    Order Lyrics hear_level: f64 = 0.04, 0.005, 0.3, 0.005;
    /// Pausa que separa dois trechos (s).
    Order Lyrics hear_pause: f64 = 0.6, 0.1, 3.0, 0.1;
    /// Trecho de voz mais curto que vale (s).
    Order Lyrics hear_min: f64 = 0.15, 0.0, 2.0, 0.05;
    /// Trechos separados por menos que isto viram um só (s).
    Order Lyrics hear_join: f64 = 2.5, 0.0, 10.0, 0.5;
    /// Maior trecho (s); a transcrição ouve até 30.
    Order Lyrics hear_max: f64 = 28.0, 5.0, 30.0, 1.0;
    /// Trecho longo é cortado no ponto mais baixo depois desta fração do maior.
    Order Lyrics hear_cut: f64 = 0.6, 0.1, 0.95, 0.05;
    /// Folga antes e depois de cada trecho (s).
    Order Lyrics hear_pad: f64 = 0.15, 0.0, 1.0, 0.05;
    /// Preço, em palavras, de sair da ordem em que a letra foi escrita.
    Order Lyrics order_jump: f64 = 1.0, 0.0, 10.0, 0.1;
    /// Preço de uma palavra ouvida que não está na letra.
    Order Lyrics order_extra: f64 = 0.7, 0.0, 5.0, 0.1;
    /// Preço de uma palavra da letra que não foi ouvida.
    Order Lyrics order_miss: f64 = 0.7, 0.0, 5.0, 0.1;
    /// Peso da diferença entre a palavra ouvida e a escrita.
    Order Lyrics order_unlike: f64 = 1.5, 0.5, 5.0, 0.1;

    /// Inglês: dividir como o dicionário Moby (a-lone).
    Syllables Notes syl_moby: bool = true, 0.0, 1.0, 1.0;
    /// Inglês: plural que o Moby não tem divide como a base (at-oms).
    Syllables Notes syl_plural: bool = true, 0.0, 1.0, 1.0;
    /// Inglês: a contagem de sílabas do CMUdict corrige a hifenização (wan-ted).
    Syllables Notes syl_cmu: bool = true, 0.0, 1.0, 1.0;
    /// Inglês: "es", "ed" e "e" no fim grudam na sílaba anterior.
    Syllables Notes syl_suffix: bool = true, 0.0, 1.0, 1.0;
    /// Menor pedaço no começo da palavra, na hifenização (letras).
    Syllables Notes syl_left: usize = 1, 1.0, 4.0, 1.0;
    /// Menor pedaço no fim da palavra, na hifenização (letras).
    Syllables Notes syl_right: usize = 2, 1.0, 4.0, 1.0;

    /// Preço, por quadro de 20 ms, de deixar entre as linhas voz que não está na letra.
    Align Notes align_filler: f64 = 1.0, 0.0, 10.0, 0.1;
    /// Fração do pico acima da qual o áudio entra na normalização de volume.
    Align Notes align_loud: f64 = 0.02, 0.001, 0.5, 0.005;
    /// Pedaço de áudio que a rede ouve por vez (s).
    Align Notes align_chunk: f64 = 30.0, 5.0, 120.0, 5.0;
    /// Sobra de cada lado do pedaço (s).
    Align Notes align_pad: f64 = 3.0, 0.0, 10.0, 0.5;

    /// Volume mínimo da voz, em fração do volume típico.
    Pitch Notes voice_level: f64 = 0.03, 0.005, 0.3, 0.005;
    /// Janela que mede o volume (amostras a 16 kHz).
    Pitch Notes level_window: usize = 512, 128.0, 4096.0, 128.0;
    /// Percentil do volume da faixa que é o volume típico.
    Pitch Notes level_typical: f64 = 95.0, 50.0, 100.0, 1.0;
    /// Limiar do YIN, o segundo detector.
    Pitch Notes yin_threshold: f64 = 0.15, 0.05, 0.5, 0.01;
    /// Janela do YIN (amostras a 16 kHz).
    Pitch Notes yin_window: usize = 1024, 256.0, 4096.0, 256.0;

    /// A rede marca a letra um pouco depois de a voz começar: negativo adianta (s).
    Edges Notes onset: f64 = -0.03, -0.2, 0.2, 0.01;
    /// Tom confiável depois da consoante final (m, n, l cantados) entra na altura.
    Edges Notes coda_keep: bool = true, 0.0, 1.0, 1.0;
    /// Fração mínima com tom depois da consoante final.
    Edges Notes coda_tone: f64 = 0.6, 0.0, 1.0, 0.05;
    /// Vogal que precisa sobrar antes da consoante final (s).
    Edges Notes coda_min: f64 = 0.04, 0.0, 0.3, 0.01;
    /// Silêncio que fecha a caixa (s).
    Edges Notes quiet_len: f64 = 0.12, 0.02, 1.0, 0.01;
    /// Também é silêncio o volume abaixo desta fração do pico da sílaba.
    Edges Notes quiet_rel: f64 = 0.05, 0.0, 0.5, 0.01;
    /// O silêncio só fecha a caixa depois disto de vogal (s).
    Edges Notes quiet_after: f64 = 0.05, 0.0, 0.5, 0.01;
    /// Voz que volta este tanto mais baixa depois de um vale é voz de fundo (dB; 0 = desligado).
    Edges Notes dip_db: f64 = 8.0, 0.0, 30.0, 1.0;
    /// Volume do vale, em fração do pico da sílaba.
    Edges Notes dip_rel: f64 = 0.1, 0.02, 0.5, 0.01;
    /// Trecho depois do vale que é comparado com o corpo da sílaba (s).
    Edges Notes dip_window: f64 = 0.4, 0.1, 2.0, 0.05;

    /// Certeza mínima do detector para o ponto entrar na altura.
    Height Notes conf: f64 = 0.5, 0.0, 1.0, 0.05;
    /// Mediana da curva, em quadros de 10 ms (ímpar).
    Height Notes smooth: usize = 5, 1.0, 21.0, 2.0;
    /// Começo da vogal que não entra na altura (s).
    Height Notes attack: f64 = 0.04, 0.0, 0.3, 0.01;
    /// Menor vogal em que o ataque é ignorado (s).
    Height Notes attack_min: f64 = 0.12, 0.0, 1.0, 0.01;
    /// Com menos tom que isto a sílaba fica sem afinação (s).
    Height Notes min_voiced: f64 = 0.05, 0.0, 0.5, 0.01;
    /// Quantil dos pontos que dá a altura da caixa (0,5 = mediana).
    Height Notes quantile: f64 = 0.6, 0.0, 1.0, 0.05;
    /// Preço de uma nota fora da escala da música (semitons).
    Height Notes snap: f64 = 0.2, 0.0, 1.0, 0.05;
    /// Nossa nota, a do SwiftF0 e a do YIN disputam em cada pedaço.
    Height Notes fuse: bool = true, 0.0, 1.0, 1.0;

    /// Preço de cada divisão da sílaba (semitons² x quadros).
    Split Notes split_cost: f64 = 12.0, 0.5, 200.0, 0.5;
    /// Menor pedaço (s).
    Split Notes min_piece: f64 = 0.2, 0.02, 1.0, 0.01;
    /// Pedaços vizinhos mais próximos que isto viram um só (semitons).
    Split Notes min_diff: f64 = 0.8, 0.0, 3.0, 0.1;
    /// Pedaço que balança mais que isto é rampa e junta com um vizinho (semitons).
    Split Notes flat: f64 = 0.35, 0.0, 3.0, 0.05;
    /// Rampa não junta com vizinho a esta distância ou mais (semitons).
    Split Notes max_join: f64 = 2.0, 0.5, 24.0, 0.5;

    /// Oscilação rápida em volta de uma média vira a média.
    Vibrato Notes vibrato: bool = true, 0.0, 1.0, 1.0;
    /// Faixa do vibrato (Hz).
    Vibrato Notes vib_min_hz: f64 = 4.0, 1.0, 10.0, 0.5;
    Vibrato Notes vib_max_hz: f64 = 8.0, 2.0, 15.0, 0.5;
    /// Trecho em que se procura a oscilação (s).
    Vibrato Notes vib_window: f64 = 0.4, 0.2, 1.5, 0.05;
    /// Oscilações seguidas para contar como vibrato.
    Vibrato Notes vib_cycles: f64 = 2.0, 1.0, 8.0, 0.5;
    /// Parte da energia da oscilação que precisa estar na faixa.
    Vibrato Notes vib_share: f64 = 0.5, 0.1, 1.0, 0.05;
    /// Amplitude (semitons).
    Vibrato Notes vib_min: f64 = 0.15, 0.0, 2.0, 0.05;
    Vibrato Notes vib_max: f64 = 1.5, 0.2, 4.0, 0.1;

    /// Linhas com a mesma melodia votam nota a nota.
    Repeats Notes rep_vote: bool = true, 0.0, 1.0, 1.0;
    /// Parte do contorno na mesma nota para duas linhas serem gêmeas.
    Repeats Notes rep_match: f64 = 0.7, 0.3, 1.0, 0.05;
    /// Parte do tempo com nota nas duas linhas.
    Repeats Notes rep_cover: f64 = 0.6, 0.2, 1.0, 0.05;
    /// Razão mínima entre as durações das duas linhas.
    Repeats Notes rep_len: f64 = 0.8, 0.5, 1.0, 0.05;
    /// Votos mínimos num ponto, contando a própria linha.
    Repeats Notes rep_votes: usize = 3, 2.0, 8.0, 1.0;

    /// A voz que cai ou sobe no fim da nota não entra na altura.
    Slides Notes slide_end: bool = true, 0.0, 1.0, 1.0;
    /// Velocidade mínima do deslize (semitons/s).
    Slides Notes slide_rate: f64 = 10.0, 2.0, 60.0, 1.0;
    /// Tamanho mínimo do deslize (semitons).
    Slides Notes slide_min: f64 = 1.5, 0.5, 12.0, 0.5;
    /// Duração máxima do deslize (s).
    Slides Notes slide_max: f64 = 0.3, 0.05, 1.0, 0.05;
    /// Deslize a menos disto da ponta da vogal é entrada ou saída (s).
    Slides Notes slide_edge: f64 = 0.05, 0.0, 0.3, 0.01;
    /// Sílaba longa que passeia por várias notas é melisma: duração (s) e faixa (semitons). Só aparece na tela.
    Slides Notes mel_len: f64 = 0.6, 0.2, 3.0, 0.1;
    Slides Notes mel_range: f64 = 2.0, 0.5, 12.0, 0.5;

    /// Sílaba sem afinação: usar o YIN.
    Fill Notes fill_second: bool = true, 0.0, 1.0, 1.0;
    /// Certeza mínima do YIN.
    Fill Notes fill_conf: f64 = 0.8, 0.0, 1.0, 0.05;
    /// Volume mínimo para o YIN, em fração do volume mínimo da voz.
    Fill Notes fill_level: f64 = 0.3, 0.0, 2.0, 0.05;
    /// Tom mínimo do YIN na sílaba (s).
    Fill Notes fill_min: f64 = 0.05, 0.0, 0.5, 0.01;
    /// Maior distância entre os quartis da altura do YIN (semitons).
    Fill Notes fill_spread: f64 = 1.5, 0.0, 12.0, 0.5;
    /// Depois do YIN: copiar de outra repetição da linha.
    Fill Notes fill_repeat: bool = true, 0.0, 1.0, 1.0;

    /// Erro de oitava: as duas vizinhas a menos disto uma da outra (semitons).
    Octave Notes oct_pair: f64 = 5.0, 0.0, 12.0, 0.5;
    /// Distância das vizinhas depois de mudar a oitava (semitons).
    Octave Notes oct_tol: f64 = 2.5, 0.0, 6.0, 0.5;
    /// Distância das vizinhas para suspeitar (semitons).
    Octave Notes oct_far: f64 = 9.0, 3.0, 12.0, 0.5;

    /// Resolução do tempo no `.txt`: cada batida vale 15/BPM s.
    File Notes bpm: f64 = 400.0, 100.0, 2000.0, 50.0;

    /// Sílaba com certeza abaixo disto vira ponto a conferir.
    Review Notes rev_conf: f64 = 0.35, 0.0, 1.0, 0.05;
    /// Encaixe com confiança abaixo disto vira ponto a conferir.
    Review Notes rev_align: f64 = 0.2, 0.0, 1.0, 0.05;
    /// Somada à confiança do encaixe na certeza da sílaba.
    Review Notes rev_bonus: f64 = 0.3, 0.0, 1.0, 0.05;
    /// Só oferece opções se a nota difere da outra repetição em mais que isto (semitons).
    Review Notes rev_apart: f64 = 1.0, 0.0, 6.0, 0.5;
    /// Menor sílaba com opções (s).
    Review Notes rev_min: f64 = 0.12, 0.0, 1.0, 0.01;
    /// Percentis da curva que viram a opção baixa e a alta.
    Review Notes rev_low: f64 = 20.0, 0.0, 50.0, 5.0;
    Review Notes rev_high: f64 = 85.0, 50.0, 100.0, 5.0;
    /// Pontos mínimos para uma opção.
    Review Notes rev_points: usize = 5, 1.0, 50.0, 1.0;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_item_reads_writes_and_defaults() {
        let mut c = Criteria::default();
        for i in items() {
            assert_eq!(c.get(i.key), Some(i.default), "{}", i.key);
            assert!((i.min..=i.max).contains(&i.default), "{}", i.key);
            assert!(
                c.set(i.key, i.max) && c.get(i.key) == Some(i.max),
                "{}",
                i.key
            );
            assert!(!c.set(i.key, i.max + 1.0) && c.get(i.key) == Some(i.max));
        }
        assert!(!c.set("nada", 0.0) && c.get("nada").is_none());
    }

    #[test]
    fn missing_values_are_the_defaults() {
        let c: Criteria = serde_json::from_str(r#"{"snap": 0.5, "de_outra_versao": 1}"#).unwrap();
        let expected = Criteria {
            snap: 0.5,
            ..Criteria::default()
        };
        assert_eq!(c, expected);
    }
}
