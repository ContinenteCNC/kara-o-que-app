//! Letra em linhas, palavras e sílabas.

use crate::criteria::Criteria;
use flate2::read::GzDecoder;
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::io::Read;
use std::sync::LazyLock;
use unicode_normalization::UnicodeNormalization;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub enum Lang {
    #[serde(rename = "pt")]
    Portuguese,
    #[serde(rename = "en")]
    English,
}

impl Lang {
    /// O código do Whisper.
    pub fn code(self) -> &'static str {
        match self {
            Self::Portuguese => "pt",
            Self::English => "en",
        }
    }

    pub fn from_code(code: &str) -> Option<Self> {
        [Self::Portuguese, Self::English]
            .into_iter()
            .find(|l| l.code() == code)
    }

    /// Na tag `#LANGUAGE`.
    pub fn tag(self) -> &'static str {
        match self {
            Self::Portuguese => "Portuguese",
            Self::English => "English",
        }
    }
}

/// Linhas → palavras → sílabas.
pub type Lines = Vec<Vec<Vec<String>>>;

/// Minúsculas, sem acento, só letras e apóstrofo.
pub fn plain(s: &str) -> String {
    let letters = s.to_lowercase();
    let letters = letters.chars().map(|c| match c {
        '’' | '‘' | '`' | '´' => '\'',
        c => c,
    });
    letters
        .nfd()
        .filter(|c| c.is_ascii_alphabetic() || *c == '\'')
        .collect()
}

fn vowel(c: char) -> bool {
    matches!(c, 'a' | 'e' | 'i' | 'o' | 'u' | 'y')
}

pub fn is_vowel(c: char) -> bool {
    plain(c.encode_utf8(&mut [0; 4]))
        .chars()
        .next()
        .is_some_and(vowel)
}

fn unpack(gz: &[u8]) -> String {
    let mut text = String::new();
    GzDecoder::new(gz)
        .read_to_string(&mut text)
        .expect("dados embutidos");
    text
}

/// Divisão do inglês como nos dicionários de pronúncia ("a|lone"): Moby Hyphenator II, domínio público.
static MOBY: LazyLock<HashMap<String, Vec<String>>> = LazyLock::new(|| {
    let text = unpack(include_bytes!("../data/moby-en.gz"));
    let lines = text
        .lines()
        .filter(|l| !l.is_empty() && !l.starts_with('#'));
    lines
        .map(|l| {
            (
                l.replace('|', ""),
                l.split('|').map(str::to_owned).collect(),
            )
        })
        .collect()
});

/// Número de sílabas de cada palavra do CMUdict, quando a pronúncia dá um número só.
static CMU: LazyLock<HashMap<String, usize>> = LazyLock::new(|| {
    let text = unpack(include_bytes!("../data/cmudict-silabas.gz"));
    let lines = text.lines().filter(|l| !l.starts_with('#'));
    lines
        .filter_map(|l| l.split_once(' '))
        .filter_map(|(w, n)| Some((w.to_owned(), n.trim().parse().ok()?)))
        .collect()
});

/// Hifenização de Liang com os dicionários do LibreOffice.
struct Hyphens {
    /// Letras do padrão → onde começam os valores e quais são.
    patterns: HashMap<Vec<char>, (usize, Vec<u8>)>,
    longest: usize,
}

impl Hyphens {
    fn new(dic: &str) -> Self {
        let mut patterns = HashMap::new();
        for line in dic.lines().skip(1).map(str::trim) {
            let header = line.contains("HYPHENMIN") || line.starts_with(['%', '#']);
            if header || line.is_empty() {
                continue;
            }
            let (mut letters, mut values) = (Vec::new(), vec![0]);
            for c in line.chars() {
                if let Some(d) = c.to_digit(10) {
                    *values.last_mut().expect("nunca vazio") = d as u8;
                } else {
                    letters.push(c);
                    values.push(0);
                }
            }
            let Some(first) = values.iter().position(|v| *v > 0) else {
                continue;
            };
            values.drain(..first);
            patterns.insert(letters, (first, values));
        }
        let longest = patterns.keys().map(Vec::len).max().unwrap_or(0);
        Self { patterns, longest }
    }

    /// Pedaços da palavra, com `left` e `right` letras no mínimo nas pontas.
    fn split(&self, word: &str, left: usize, right: usize) -> Vec<String> {
        let letters: Vec<char> = word.chars().collect();
        let mut dotted = vec!['.'];
        dotted.extend(word.to_lowercase().chars());
        dotted.push('.');
        let mut points = vec![0u8; dotted.len() + 1];
        for i in 0..dotted.len() {
            for j in i + 1..=(i + self.longest).min(dotted.len()) {
                if let Some((from, values)) = self.patterns.get(&dotted[i..j]) {
                    for (p, v) in points[i + from..].iter_mut().zip(values) {
                        *p = (*p).max(*v);
                    }
                }
            }
        }
        let mut out = vec![String::new()];
        for (i, c) in letters.iter().enumerate() {
            let cut = i >= left && i + right <= letters.len() && points[i + 1] % 2 == 1;
            if cut {
                out.push(String::new());
            }
            out.last_mut().expect("nunca vazio").push(*c);
        }
        out
    }
}

static ENGLISH: LazyLock<Hyphens> =
    LazyLock::new(|| Hyphens::new(include_str!("../data/hyph_en_US.dic")));
static PORTUGUESE: LazyLock<Hyphens> =
    LazyLock::new(|| Hyphens::new(include_str!("../data/hyph_pt_BR.dic")));

/// Palavra que o Moby só tem sem o "s" do fim: as sílabas da base, com o final na última ("es" só é sílaba nova depois
/// de som de s).
fn plural(w: &str) -> Option<Vec<String>> {
    if let Some(base) = w.strip_suffix("es")
        && ["s", "x", "z", "ch", "sh"]
            .iter()
            .any(|e| base.ends_with(e))
        && let Some(parts) = MOBY.get(base)
    {
        let mut parts = parts.clone();
        parts.push("es".into());
        return Some(parts);
    }
    let base = w.strip_suffix('s').filter(|b| !b.ends_with('s'))?;
    let mut parts = MOBY.get(base)?.clone();
    parts.last_mut()?.push('s');
    Some(parts)
}

/// Corta a palavra como está escrita depois de tantas letras em cada pedaço.
fn cut(word: &str, sizes: &[usize]) -> Vec<String> {
    let mut out = vec![String::new()];
    let mut n = 0;
    for c in word.chars() {
        if c.is_alphabetic() {
            if out.len() < sizes.len() && n == sizes[out.len() - 1] {
                out.push(String::new());
                n = 0;
            }
            n += 1;
        }
        out.last_mut().expect("nunca vazio").push(c);
    }
    out
}

/// Divide nos grupos de vogais, com uma consoante do meio na sílaba seguinte; o "e" mudo do fim não conta.
fn by_vowels(word: &str, n: usize) -> Option<Vec<String>> {
    let letters: Vec<char> = word.chars().collect();
    let mut groups = crate::math::runs(letters.iter().map(|c| vowel(c.to_ascii_lowercase())));
    if plain(word).ends_with('e') && groups.len() > n {
        groups.pop();
    }
    if groups.len() != n || n < 2 {
        return None;
    }
    let cuts = groups
        .windows(2)
        .map(|g| g[0].1 + (g[1].0 - g[0].1).saturating_sub(1));
    let ends: Vec<usize> = cuts.chain([letters.len()]).collect();
    let starts = [0].into_iter().chain(ends.iter().copied());
    Some(
        starts
            .zip(&ends)
            .map(|(a, b)| letters[a..*b].iter().collect())
            .collect(),
    )
}

pub fn split_word(word: &str, lang: Lang, c: &Criteria) -> Vec<String> {
    let english = lang == Lang::English;
    let key = plain(word).replace('\'', "");
    let mut known = None;
    if english && c.syl_moby {
        known = MOBY.get(&key).cloned();
        if known.is_none() && c.syl_plural {
            known = plural(&key);
        }
    }
    let letters = word.chars().filter(|c| c.is_alphabetic()).count();
    let fits = |m: &&Vec<String>| {
        m.iter().all(|x| x.chars().any(vowel))
            && m.iter().map(|x| x.chars().count()).sum::<usize>() == letters
    };
    let parts = if let Some(m) = known.as_ref().filter(fits) {
        let sizes: Vec<usize> = m.iter().map(|x| x.chars().count()).collect();
        cut(word, &sizes)
    } else {
        let dic = if english { &ENGLISH } else { &PORTUGUESE };
        dic.split(word, c.syl_left, c.syl_right)
    };
    // Pedaço sem vogal gruda no vizinho.
    let mut out: Vec<String> = Vec::new();
    for p in parts {
        let core = plain(&p);
        let silent = english && c.syl_suffix && matches!(&*core, "es" | "ed" | "e");
        match out.last_mut() {
            Some(last) if silent || !core.chars().any(vowel) => last.push_str(&p),
            _ => out.push(p),
        }
    }
    if out.len() > 1 {
        let first = plain(&out[0]);
        // "y-ou" é uma sílaba só.
        if !first.strip_prefix('y').unwrap_or(&first).chars().any(vowel) {
            let first = out.remove(0);
            out[0].insert_str(0, &first);
        }
    }
    if english
        && known.is_none()
        && c.syl_cmu
        && let Some(n) = CMU.get(&key)
        && out.len() != *n
    {
        if let Some(parts) = by_vowels(word, *n) {
            out = parts;
        } else if *n == 1 {
            out = vec![word.to_owned()];
        }
    }
    out
}

/// Uma frase por linha. Linha sem nenhuma palavra fica de fora.
pub fn parse(text: &str, lang: Lang, c: &Criteria) -> Lines {
    let words = |l: &str| -> Vec<Vec<String>> {
        let words = l.split_whitespace().filter(|w| !plain(w).is_empty());
        words.map(|w| split_word(w, lang, c)).collect()
    };
    text.lines().map(words).filter(|l| !l.is_empty()).collect()
}

/// Linhas da letra que têm alguma palavra, com espaços normais.
pub fn clean(text: &str) -> Vec<String> {
    let lines = text.lines().filter(|l| !plain(l).is_empty());
    lines
        .map(|l| l.split_whitespace().collect::<Vec<_>>().join(" "))
        .collect()
}

const COMMON_PT: &str = "que de não nao eu você voce o a os as um uma é e do da no na em meu minha pra para com se \
    mais por te me vou sem tudo quando como só so ao seu sua nos nós isso";
const COMMON_EN: &str = "the you i to and it me my is in that of your be all on don't i'm we can just what so for \
    this know never love like with when it's not";

/// Idioma pelas palavras comuns; `None` se a letra não decide.
pub fn guess_lang(text: &str) -> Option<Lang> {
    let text = text.to_lowercase().replace('’', "'");
    let words = text.split(|c: char| !(c.is_alphanumeric() || c == '_' || c == '\''));
    let words: Vec<&str> = words.filter(|w| !w.is_empty()).collect();
    let count = |common: &str| {
        let common: Vec<&str> = common.split(' ').collect();
        words.iter().filter(|w| common.contains(w)).count()
    };
    let (pt, en) = (count(COMMON_PT), count(COMMON_EN));
    let (best, other, lang) = if pt >= en {
        (pt, en, Lang::Portuguese)
    } else {
        (en, pt, Lang::English)
    };
    (best >= 5 && best >= 2 * other).then_some(lang)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn split(line: &str, lang: Lang) -> String {
        let lines = parse(line, lang, &Criteria::default());
        let words: Vec<String> = lines[0].iter().map(|w| w.join("-")).collect();
        words.join(" ")
    }

    #[test]
    fn english_like_a_pronouncing_dictionary() {
        let e = |s| split(s, Lang::English);
        assert_eq!(e("Alone, away again"), "A-lone, a-way a-gain");
        assert_eq!(e("you your every"), "you your eve-ry");
        assert_eq!(
            e("atoms boxes makes lived wanted"),
            "at-oms bo-xes makes lived wan-ted"
        );
    }

    #[test]
    fn portuguese_with_accents_and_punctuation() {
        let p = |s| split(s, Lang::Portuguese);
        assert_eq!(p("Não coração, telhado!"), "Não co-ra-ção, te-lha-do!");
    }

    #[test]
    fn lines_without_words_are_out() {
        assert_eq!(clean(" a  b \n\n --- \nc"), ["a b", "c"]);
        assert!(parse("...\n", Lang::English, &Criteria::default()).is_empty());
        assert_eq!(plain("D’Água é"), "d'aguae");
    }

    #[test]
    fn language_by_common_words() {
        assert_eq!(
            guess_lang("eu não sei o que você quer de mim"),
            Some(Lang::Portuguese)
        );
        assert_eq!(
            guess_lang("I know that you and I don’t love me"),
            Some(Lang::English)
        );
        assert_eq!(guess_lang("la la la"), None);
    }
}
