//! TUDO o que sabemos do HTML do USDB fica aqui: endereços, campos de formulário, frases de controle e o formato
//! das páginas. Quando o site mudar, conserta-se só este arquivo (e as páginas de teste em `tests/fixtures`).
//!
//! Legenda dos comentários, a mesma do desenho aprovado:
//! - [C] confirmado no desenho (lido no código do USDB Syncer pela avaliação; aqui reescrito do zero).
//! - [S] suposição nossa, a CONFIRMAR no site quando o Bruno tiver a autorização do pessoal do USDB.
//! - [V] visto no site de verdade em 2026-12-21 (página inicial e lista sem login; 3 pedidos, sem robots.txt).
//!
//! As páginas de teste atuais são SINTÉTICAS, escritas por nós a partir dessas suposições.

use crate::UsdbError;
use crate::transport::{Method, Request};

/// [C] O site. Sem barra no fim; os caminhos começam com `/`.
pub const BASE: &str = "https://usdb.animux.de";

/// [C] Frase da página quando usuário ou senha estão errados (versão em inglês do site).
/// [S] O site também fala alemão e francês: faltam as frases nessas línguas.
pub const LOGIN_INVALID: &[&str] = &["Login or Password invalid"];

/// [C][V] Frase das páginas que exigem login quando a sessão caiu (versão em inglês do site; vista na lista sem login:
/// "You are not logged in. Login to use this function.").
/// [S] Faltam alemão e francês.
pub const NOT_LOGGED_IN: &[&str] = &["You are not logged in"];

/// O que a pessoa digitou para buscar. Vazio = não filtra por esse campo. Os mesmos campos do formulário de busca
/// do site (página de lista).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Query {
    pub artist: String,
    pub title: String,
    pub edition: String,
    pub language: String,
    pub genre: String,
    pub year: String,
    pub creator: String,
    /// Valor de `order` do site (ver [`ORDERS`]); vazio = o padrão do site.
    pub order: String,
    pub descending: bool,
    /// Músicas por página: 0 = [`PAGE_SIZE`]; no máximo [`PAGE_SIZE`].
    pub limit: u32,
    /// A partir de qual música (páginas seguintes).
    pub start: u32,
    /// Só com notas douradas.
    pub golden: bool,
    /// Só as conferidas pelo site ([SC]).
    pub checked: bool,
}

/// [V] Opções de `order` do formulário de busca (2026-12-21): data, artista, título, gênero, ano, edição, notas
/// douradas, idioma, criador, nota, visualizações e última mudança.
pub const ORDERS: &[&str] = &[
    "id",
    "interpret",
    "title",
    "genre",
    "year",
    "edition",
    "golden",
    "language",
    "autor",
    "rating",
    "views",
    "lastchange",
];

/// Uma linha do resultado da busca.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SongHit {
    pub id: u32,
    pub artist: String,
    pub title: String,
    /// Colunas que vierem depois de artista e título (edição, idioma...), como texto, na ordem da página.
    pub extra: Vec<String>,
}

/// O `.txt` baixado, já sem o HTML em volta.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SongTxt {
    pub id: u32,
    pub text: String,
}

impl SongTxt {
    /// Valor de uma tag do cabeçalho (`#ARTIST:` etc.), sem diferenciar maiúsculas.
    pub fn tag(&self, name: &str) -> Option<&str> {
        self.text.lines().find_map(|line| {
            let line = line.trim_start_matches('\u{feff}').trim();
            let (key, value) = line.strip_prefix('#')?.split_once(':')?;
            key.trim().eq_ignore_ascii_case(name).then(|| value.trim())
        })
    }
}

fn form(fields: &[(&str, &str)]) -> Vec<(String, String)> {
    fields
        .iter()
        .map(|(k, v)| (k.to_string(), v.to_string()))
        .collect()
}

/// [C] Login: formulário (POST) para a página inicial com usuário, senha e o botão "Login".
/// [V] Campos do formulário da página inicial: `user`, `pass`, `login` (valor "Login"); `remember` fica de fora: o
/// programa não pede para o site lembrar, a sessão vale enquanto o programa está aberto.
pub fn login_request(user: &str, password: &str) -> Request {
    Request {
        method: Method::Post,
        url: format!("{BASE}/index.php"),
        form: form(&[("user", user), ("pass", password), ("login", "Login")]),
        headers: Vec::new(),
    }
}

/// [V] Página do termo de licença que o site mostra antes do cadastro (o botão "I accept" só libera depois de 5 s).
pub const LICENSE_URL: &str = "https://usdb.animux.de/index.php?link=lizenz";

/// [V] Cadastro (sem captcha, visto em 2026-12-21): POST para `?link=register` com `user`, `mail`, `pass`, `pass2`
/// (obrigatórios), `show_pm=1` (marcado por padrão no site), `sprache` (English/German/French) e `Submit`. Os campos
/// opcionais (site, cidade, profissão, mostrar e-mail) ficam vazios.
pub fn register_request(user: &str, mail: &str, password: &str, language: &str) -> Request {
    Request {
        method: Method::Post,
        url: format!("{BASE}/index.php?link=register"),
        form: form(&[
            ("user", user),
            ("mail", mail),
            ("pass", password),
            ("pass2", password),
            ("website", ""),
            ("wohnort", ""),
            ("beruf", ""),
            ("show_pm", "1"),
            ("sprache", language),
            ("Submit", "Submit"),
        ]),
        headers: Vec::new(),
    }
}

/// [S] O cadastro não foi aceito se a resposta ainda traz o formulário (o campo de repetir a senha). O texto do
/// erro do site não é lido: a página fica guardada para conferirmos.
pub fn register_failed(html: &str) -> bool {
    html.contains("name=\"pass2\"")
}

/// [C] Login deu errado se a resposta tem a frase de senha inválida.
pub fn login_failed(html: &str) -> bool {
    LOGIN_INVALID.iter().any(|p| html.contains(p))
}

pub fn not_logged_in(html: &str) -> bool {
    NOT_LOGGED_IN.iter().any(|p| html.contains(p))
}

/// Quantos resultados por página (o desenho: a primeira página, até 100).
pub const PAGE_SIZE: u32 = 100;

/// Busca sob demanda na página de lista do próprio site.
/// [V] O formulário de busca (2026-12-21, página guardada) manda POST para `?link=list` com `interpret`, `title`,
/// `edition`, `language`, `genre`, `year`, `creator`, `order` (ver [`ORDERS`]), `ud` (`asc`/`desc`), `limit`,
/// `start`, e as caixas `golden=1` e `songcheck=1` só quando marcadas. `details=1` (amostra e capa) acrescenta
/// colunas: não mandamos, para a 1ª coluna ser o artista.
pub fn search_request(query: &Query) -> Request {
    let limit = match query.limit {
        0 => PAGE_SIZE,
        n => n.min(PAGE_SIZE),
    }
    .to_string();
    let start = query.start.to_string();
    let mut fields = vec![
        ("interpret", query.artist.trim()),
        ("title", query.title.trim()),
        ("edition", query.edition.trim()),
        ("language", query.language.trim()),
        ("genre", query.genre.trim()),
        ("year", query.year.trim()),
        ("creator", query.creator.trim()),
    ];
    if ORDERS.contains(&query.order.as_str()) {
        fields.push(("order", &query.order));
        fields.push(("ud", if query.descending { "desc" } else { "asc" }));
    }
    fields.push(("limit", &limit));
    fields.push(("start", &start));
    if query.golden {
        fields.push(("golden", "1"));
    }
    if query.checked {
        fields.push(("songcheck", "1"));
    }
    Request {
        method: Method::Post,
        url: format!("{BASE}/index.php?link=list"),
        form: form(&fields),
        headers: Vec::new(),
    }
}

/// [V] Visto em 2026-12-21 (busca "Nirvana", página guardada no PC do Bruno): cada música é um
/// `<tr class="list_tr1|list_tr2" data-songid="ID">`, com `show_detail(ID)` em cada célula. O cabeçalho
/// (`<tr class="list_head">`, sem `</tr>`) dá a ordem das colunas pelos ids `list_artist`, `list_title`, `list_genre`,
/// `list_year`, `list_edition`, `list_gnotes`, `list_language`, `list_autor`, `list_rating` (estrelas em imagens
/// `star.png`) e `list_views`. Sem cabeçalho, a 1ª célula com texto é o artista e a 2ª o título.
///
/// `extra` sai na ordem idioma, edição, ano e nota em estrelas ("★★★"), só os que existirem.
pub fn parse_list(html: &str) -> Result<Vec<SongHit>, UsdbError> {
    let mut columns: Vec<String> = Vec::new();
    let mut hits = Vec::new();
    for row in blocks(html, "tr") {
        if row.open.contains("list_head") {
            columns = blocks(row.inner, "td")
                .map(|c| column_id(c.inner).unwrap_or_default())
                .collect();
            continue;
        }
        let Some(id) = attr_number(row.open, "data-songid")
            .or_else(|| detail_id(row.open))
            .or_else(|| detail_id(row.inner))
        else {
            continue;
        };
        let raw: Vec<&str> = blocks(row.inner, "td").map(|c| c.inner).collect();
        let cell = |name: &str| {
            let at = columns.iter().position(|c| c == name)?;
            raw.get(at).copied()
        };
        let hit = if columns.iter().any(|c| c == "artist") && columns.iter().any(|c| c == "title") {
            let text = |name: &str| cell(name).map(text_of).unwrap_or_default();
            let stars = cell("rating").map_or(0, |c| c.matches("star.png").count());
            let extra = [
                text("language"),
                text("edition"),
                text("year"),
                "★".repeat(stars),
            ]
            .into_iter()
            .filter(|e| !e.is_empty())
            .collect();
            SongHit {
                id,
                artist: text("artist"),
                title: text("title"),
                extra,
            }
        } else {
            // Células vazias no começo (capa, amostra) ficam de fora: a primeira com texto é o artista.
            let cells: Vec<String> = raw
                .iter()
                .map(|c| text_of(c))
                .skip_while(String::is_empty)
                .collect();
            if cells.len() < 2 {
                return Err(UsdbError::SiteChanged(format!(
                    "linha {id} da lista com {} células",
                    cells.len()
                )));
            }
            SongHit {
                id,
                artist: cells[0].clone(),
                title: cells[1].clone(),
                extra: cells[2..]
                    .iter()
                    .filter(|c| !c.is_empty())
                    .cloned()
                    .collect(),
            }
        };
        if hit.title.is_empty() {
            return Err(UsdbError::SiteChanged(format!(
                "linha {id} da lista sem título"
            )));
        }
        hits.push(hit);
    }
    // Página sem nenhuma linha: "nenhum resultado". A API guarda a página quando a busca volta vazia, para conferir.
    Ok(hits)
}

/// `list_artist` -> `artist`, no `id` de um link do cabeçalho.
fn column_id(cell: &str) -> Option<String> {
    let rest = &cell[cell.find("id=\"list_")? + "id=\"list_".len()..];
    Some(rest[..rest.find('"')?].to_string())
}

fn attr_number(open_tag: &str, name: &str) -> Option<u32> {
    let rest = &open_tag[open_tag.find(&format!("{name}=\""))? + name.len() + 2..];
    rest[..rest.find('"')?].parse().ok()
}

fn detail_id(open_tag: &str) -> Option<u32> {
    let rest = &open_tag[open_tag.find("show_detail(")? + "show_detail(".len()..];
    let digits: String = rest
        .trim_start_matches(['\'', '"', ' '])
        .chars()
        .take_while(char::is_ascii_digit)
        .collect();
    digits.parse().ok()
}

/// [V] No navegador, o download mostra uma contagem antes de entregar o `.txt` ("Please wait <b>23</b> seconds",
/// print do Bruno em 2026-12-21; 25 s na conta dele, menos para quem mandou músicas próprias). O programa faz o mesmo caminho: abre a página do download ([`txt_page_request`]), espera o tempo
/// que ela pede ([`wait_seconds`]; sem número reconhecível, [`DEFAULT_WAIT`]) e só então pede o `.txt`
/// ([`txt_request`]). Nunca encurta a espera.
pub const DEFAULT_WAIT: u32 = 25;

/// A página que o link de download abre (a da contagem).
pub fn txt_page_request(id: u32) -> Request {
    Request {
        method: Method::Get,
        url: format!("{BASE}/index.php?link=gettxt&id={id}"),
        form: Vec::new(),
        headers: Vec::new(),
    }
}

/// Os segundos que a página do download manda esperar. [V] Página real (guardada pelo programa em 2026-12-21): o texto
/// diz "Please wait <span id="timeleft">x</span> seconds" e o número está só no script da contagem, `time = 24;`,
/// que envia o formulário (`wd=1`) quando chega a 0. Lê esse número; senão, um número escrito entre "Please wait" e
/// "seconds". 0 = sem espera (contas com esse privilégio). Nada achado: `None` (quem chama usa [`DEFAULT_WAIT`]).
pub fn wait_seconds(html: &str) -> Option<u32> {
    script_time(html).or_else(|| written_wait(html))
}

/// `time = N;` no script (e não `time==0` nem `setTimeout`).
fn script_time(html: &str) -> Option<u32> {
    for (at, _) in html.match_indices("time") {
        let before = html[..at].chars().next_back();
        if before.is_some_and(|c| c.is_ascii_alphanumeric() || c == '_' || c == '.') {
            continue;
        }
        let rest = html[at + 4..].trim_start_matches([' ', '\t']);
        let Some(rest) = rest.strip_prefix('=') else {
            continue;
        };
        if rest.starts_with('=') {
            continue;
        }
        let rest = rest.trim_start_matches([' ', '\t']);
        let digits: String = rest.chars().take_while(char::is_ascii_digit).collect();
        let after = rest[digits.len()..].trim_start_matches([' ', '\t']);
        if !digits.is_empty()
            && after.starts_with(';')
            && let Ok(n) = digits.parse::<u32>()
            && n <= 300
        {
            return Some(n);
        }
    }
    None
}

/// "Please wait <b>23</b> seconds": o número entre as duas palavras, sem as tags.
fn written_wait(html: &str) -> Option<u32> {
    let low = html.to_lowercase();
    let start = low.find("please wait")? + "please wait".len();
    let end = start + low[start..].find("second")?;
    let mut text = String::new();
    let mut tag = false;
    for c in html[start..end].chars() {
        match c {
            '<' => tag = true,
            '>' => tag = false,
            c if !tag => text.push(c),
            _ => {}
        }
    }
    let n = text.trim().parse::<u32>().ok()?;
    (n <= 300).then_some(n)
}

/// A página já traz o `.txt` (sem contagem).
pub fn has_txt(html: &str) -> bool {
    blocks(html, "textarea").next().is_some()
}

/// [C] O `.txt` vem da página "gettxt" com o id da música, pedida por POST, dentro de um `<textarea>`.
/// [V] O endereço (`link=gettxt&id=`) e o campo `wd=1`: funcionou no site de verdade (Nirvana - Polly).
pub fn txt_request(id: u32) -> Request {
    Request {
        method: Method::Post,
        url: format!("{BASE}/index.php?link=gettxt&id={id}"),
        form: form(&[("wd", "1")]),
        headers: Vec::new(),
    }
}

/// Tira o `.txt` do `<textarea>` e confere que parece UltraStar (tem `#TITLE` ou `#ARTIST`).
pub fn parse_txt(id: u32, html: &str) -> Result<SongTxt, UsdbError> {
    let area = blocks(html, "textarea")
        .next()
        .ok_or_else(|| UsdbError::SiteChanged("página do .txt sem <textarea>".into()))?;
    let text = decode_entities(area.inner).replace("\r\n", "\n");
    let text = text.strip_prefix('\n').unwrap_or(&text).to_string();
    let song = SongTxt { id, text };
    if song.tag("TITLE").is_none() && song.tag("ARTIST").is_none() {
        return Err(UsdbError::SiteChanged(
            "o <textarea> não tem um .txt do UltraStar".into(),
        ));
    }
    Ok(song)
}

/// [S] Bytes da página em texto: UTF-8 se for válido, senão Latin-1 (cada byte é um caractere).
pub fn decode_body(body: &[u8]) -> String {
    match std::str::from_utf8(body) {
        Ok(s) => s.to_string(),
        Err(_) => body.iter().map(|&b| b as char).collect(),
    }
}

// ---- leitura simples de HTML: sem biblioteca, o site é pequeno e o formato fica todo aqui. ----

struct Block<'a> {
    /// A marca de abertura inteira, `<tr ...>`.
    open: &'a str,
    /// O que está entre a abertura e o fechamento.
    inner: &'a str,
}

/// Os elementos `<tag ...>...</tag>` de `html`, em ordem, sem aninhamento do mesmo nome.
fn blocks<'a>(html: &'a str, tag: &str) -> impl Iterator<Item = Block<'a>> + 'a {
    let lower = html.to_ascii_lowercase();
    let (open_pat, close_pat) = (format!("<{tag}"), format!("</{tag}"));
    let mut at = 0;
    std::iter::from_fn(move || {
        loop {
            let start = at + lower[at..].find(&open_pat)?;
            let after = start + open_pat.len();
            // `<tr` não pode casar com `<track`.
            let next = lower[after..].chars().next()?;
            if !(next == '>' || next.is_ascii_whitespace() || next == '/') {
                at = after;
                continue;
            }
            let open_end = after + lower[after..].find('>')? + 1;
            let closed = lower[open_end..].find(&close_pat);
            // [V] O site deixa marcas sem fechar (o cabeçalho da lista não tem `</tr>`): a próxima abertura da
            // mesma marca também encerra o bloco.
            let reopened = next_open(&lower[open_end..], &open_pat);
            let (close, skip) = match (closed, reopened) {
                (Some(c), Some(o)) if o < c => (open_end + o, 0),
                (Some(c), _) => (open_end + c, close_pat.len()),
                (None, Some(o)) => (open_end + o, 0),
                (None, None) => (lower.len(), 0),
            };
            at = (close + skip).min(lower.len());
            return Some(Block {
                open: &html[start..open_end],
                inner: &html[open_end..close],
            });
        }
    })
}

/// Onde a marca `open_pat` (`<tr`) abre de novo, sem casar com `<track`.
fn next_open(lower: &str, open_pat: &str) -> Option<usize> {
    let mut at = 0;
    loop {
        let start = at + lower[at..].find(open_pat)?;
        let after = start + open_pat.len();
        match lower[after..].chars().next() {
            Some(c) if c == '>' || c.is_ascii_whitespace() || c == '/' => return Some(start),
            Some(_) => at = after,
            None => return None,
        }
    }
}

/// Texto visível de um pedaço de HTML: sem marcas, entidades decodificadas, espaços juntados.
fn text_of(html: &str) -> String {
    let mut out = String::new();
    let mut in_tag = false;
    for c in html.chars() {
        match c {
            '<' => in_tag = true,
            '>' if in_tag => {
                in_tag = false;
                out.push(' ');
            }
            c if !in_tag => out.push(c),
            _ => {}
        }
    }
    decode_entities(&out)
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
}

/// Entidades do HTML: as cinco básicas, `&nbsp;` e as numéricas.
pub fn decode_entities(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut rest = s;
    while let Some(i) = rest.find('&') {
        out.push_str(&rest[..i]);
        rest = &rest[i..];
        let decoded = rest.find(';').filter(|&end| end <= 10).and_then(|end| {
            let name = &rest[1..end];
            let c = match name {
                "amp" => Some('&'),
                "lt" => Some('<'),
                "gt" => Some('>'),
                "quot" => Some('"'),
                "apos" | "#39" => Some('\''),
                "nbsp" => Some('\u{a0}'),
                _ => {
                    let n = if let Some(hex) = name.strip_prefix("#x").or(name.strip_prefix("#X")) {
                        u32::from_str_radix(hex, 16).ok()
                    } else {
                        name.strip_prefix('#').and_then(|d| d.parse().ok())
                    };
                    n.and_then(char::from_u32)
                }
            }?;
            Some((c, end + 1))
        });
        match decoded {
            Some((c, len)) => {
                out.push(c);
                rest = &rest[len..];
            }
            None => {
                out.push('&');
                rest = &rest[1..];
            }
        }
    }
    out.push_str(rest);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn entities() {
        assert_eq!(
            decode_entities("a &amp; b &lt;c&gt; &#233;&#xE9; &bogus; &"),
            "a & b <c> éé &bogus; &"
        );
    }

    #[test]
    fn login_form_has_the_three_fields() {
        let r = login_request("ana", "segredo");
        let names: Vec<&str> = r.form.iter().map(|(k, _)| k.as_str()).collect();
        assert_eq!(names, ["user", "pass", "login"]);
        assert!(!format!("{r:?}").contains("segredo"));
    }

    #[test]
    fn tr_does_not_match_track() {
        let html = "<track src=x><tr onclick=\"show_detail(5)\"><td>A</td><td>B</td></tr>";
        assert_eq!(parse_list(html).unwrap()[0].id, 5);
    }

    #[test]
    fn latin1_fallback() {
        assert_eq!(decode_body(&[b'J', 0xe9]), "Jé");
        assert_eq!(decode_body("Jé".as_bytes()), "Jé");
    }

    #[test]
    fn list_skips_empty_cover_cells() {
        let html = "<table><tr onclick=\"show_detail(7)\"><td><img src=\"c.jpg\"></td><td>Art</td><td>Tit</td><td>EN</td></tr></table>";
        let hits = super::parse_list(html).unwrap();
        assert_eq!(
            (hits[0].id, hits[0].artist.as_str(), hits[0].title.as_str()),
            (7, "Art", "Tit")
        );
        assert_eq!(hits[0].extra, ["EN"]);
    }

    #[test]
    fn list_in_the_real_format() {
        let path = concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/tests/fixtures/list_real_format.html"
        );
        let hits = super::parse_list(&std::fs::read_to_string(path).unwrap()).unwrap();
        assert_eq!(
            hits.len(),
            2,
            "a 1ª música vem logo depois do cabeçalho sem </tr>"
        );
        assert_eq!((hits[0].id, hits[0].artist.as_str()), (501, "Banda Aurora"));
        assert_eq!(hits[0].title, "Luz de Neon (Ao Vivo)");
        assert_eq!(hits[0].extra, ["Portuguese", "Edição Teste", "1994", "★★★"]);
        assert_eq!((hits[1].id, hits[1].title.as_str()), (502, "Noite & Dia"));
        assert_eq!(hits[1].extra, ["English"]);
    }
}
