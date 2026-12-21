//! O cliente do USDB contra um site FALSO: nenhum teste sai da máquina.

use koq_usdb::pace::Clock;
use koq_usdb::{Client, Config, Method, Query, Request, Response, Transport, UsdbError, save_txt};
use std::collections::VecDeque;
use std::sync::{Arc, Mutex};
use std::time::Duration;

fn page(name: &str) -> String {
    let path = format!("{}/tests/fixtures/{name}", env!("CARGO_MANIFEST_DIR"));
    std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("{path}: {e}"))
}

fn ok(name: &str) -> Result<Response, UsdbError> {
    Ok(Response {
        status: 200,
        headers: Vec::new(),
        body: page(name).into_bytes(),
    })
}

fn status(code: u16) -> Result<Response, UsdbError> {
    Ok(Response {
        status: code,
        headers: Vec::new(),
        body: Vec::new(),
    })
}

fn with_cookie(r: Result<Response, UsdbError>, cookie: &str) -> Result<Response, UsdbError> {
    let mut r = r.unwrap();
    r.headers.push(("set-cookie".into(), cookie.into()));
    Ok(r)
}

#[derive(Default)]
struct World {
    now: Duration,
    sleeps: Vec<Duration>,
    sent: Vec<(Duration, Request)>,
    replies: VecDeque<Result<Response, UsdbError>>,
}

#[derive(Clone, Default)]
struct Fake(Arc<Mutex<World>>);

impl Clock for Fake {
    fn now(&self) -> Duration {
        self.0.lock().unwrap().now
    }
    fn sleep(&self, d: Duration) {
        let mut w = self.0.lock().unwrap();
        w.now += d;
        w.sleeps.push(d);
    }
}

impl Transport for Fake {
    fn send(&mut self, request: &Request) -> Result<Response, UsdbError> {
        let mut w = self.0.lock().unwrap();
        let now = w.now;
        w.sent.push((now, request.clone()));
        // Cada pedido "leva" 100 ms.
        w.now += Duration::from_millis(100);
        w.replies.pop_front().expect("pedido a mais")
    }
}

fn setup(replies: Vec<Result<Response, UsdbError>>) -> (Client, Fake) {
    let fake = Fake::default();
    fake.0.lock().unwrap().replies = replies.into();
    let client = Client::new(
        Config::default(),
        Box::new(fake.clone()),
        Box::new(fake.clone()),
    );
    (client, fake)
}

fn header<'a>(r: &'a Request, name: &str) -> Option<&'a str> {
    r.headers
        .iter()
        .find(|(k, _)| k.eq_ignore_ascii_case(name))
        .map(|(_, v)| v.as_str())
}

#[test]
fn login_then_search() {
    let (mut c, fake) = setup(vec![
        with_cookie(ok("home.html"), "PHPSESSID=s1; path=/; HttpOnly"),
        ok("list.html"),
    ]);
    c.login("ana", "segredo").unwrap();
    assert_eq!(c.user(), Some("ana"));
    let hits = c
        .search(&Query {
            artist: "banda".into(),
            title: String::new(),
            ..Query::default()
        })
        .unwrap();
    assert_eq!(hits.len(), 2);
    assert_eq!(
        (hits[0].id, hits[0].artist.as_str(), hits[0].title.as_str()),
        (101, "Banda & Cia", "Música Um")
    );
    assert_eq!(hits[0].extra, ["[SC]-Songs", "Portuguese"]);
    assert_eq!(hits[1].title, "Canção \u{201c}Dois\u{201d}");

    let w = fake.0.lock().unwrap();
    assert_eq!(w.sent.len(), 2);
    let (t0, login) = &w.sent[0];
    let (t1, search) = &w.sent[1];
    assert_eq!(login.method, Method::Post);
    assert!(header(login, "cookie").is_none());
    assert_eq!(header(search, "cookie"), Some("PHPSESSID=s1"));
    for (_, r) in &w.sent {
        assert!(header(r, "user-agent").unwrap().starts_with("Kara-o-que/"));
        assert!(r.url.starts_with("https://usdb.animux.de/"));
    }
    assert!(
        *t1 - *t0 >= Duration::from_secs(1),
        "pedidos a menos de 1 s"
    );
    // O formulário da busca leva o que a pessoa digitou.
    assert!(search.form.contains(&("interpret".into(), "banda".into())));
}

#[test]
fn search_form_like_the_site() {
    use koq_usdb::site::search_request;
    let get = |r: &Request, k: &str| r.form.iter().find(|(n, _)| n == k).map(|(_, v)| v.clone());
    let r = search_request(&Query {
        genre: " Rock ".into(),
        year: "1991".into(),
        creator: "ana".into(),
        order: "rating".into(),
        descending: true,
        limit: 30,
        start: 30,
        golden: true,
        checked: true,
        ..Query::default()
    });
    assert_eq!(get(&r, "genre").as_deref(), Some("Rock"));
    assert_eq!(get(&r, "year").as_deref(), Some("1991"));
    assert_eq!(get(&r, "creator").as_deref(), Some("ana"));
    assert_eq!(get(&r, "order").as_deref(), Some("rating"));
    assert_eq!(get(&r, "ud").as_deref(), Some("desc"));
    assert_eq!(get(&r, "limit").as_deref(), Some("30"));
    assert_eq!(get(&r, "start").as_deref(), Some("30"));
    assert_eq!(get(&r, "golden").as_deref(), Some("1"));
    assert_eq!(get(&r, "songcheck").as_deref(), Some("1"));
    assert_eq!(get(&r, "details"), None);
    // Caixas desmarcadas não vão (como no navegador); ordem desconhecida também não; no máximo 100 por página.
    let plain = search_request(&Query {
        order: "inventada".into(),
        limit: 500,
        ..Query::default()
    });
    for k in ["golden", "songcheck", "order", "ud"] {
        assert_eq!(get(&plain, k), None, "{k}");
    }
    assert_eq!(get(&plain, "limit").as_deref(), Some("100"));
}

#[test]
fn empty_search() {
    let (mut c, _) = setup(vec![ok("home.html"), ok("list_empty.html")]);
    c.login("ana", "x").unwrap();
    assert!(c.search(&Query::default()).unwrap().is_empty());
}

#[test]
fn invalid_login() {
    let (mut c, _) = setup(vec![with_cookie(ok("login_invalid.html"), "PHPSESSID=s1")]);
    assert_eq!(c.login("ana", "errada"), Err(UsdbError::LoginInvalid));
    assert_eq!(c.user(), None);
    assert_eq!(c.txt(1), Err(UsdbError::NotLoggedIn));
}

#[test]
fn nothing_leaves_without_login_or_when_disabled() {
    let (mut c, fake) = setup(vec![]);
    assert_eq!(c.search(&Query::default()), Err(UsdbError::NotLoggedIn));
    c.set_enabled(false);
    assert_eq!(c.login("ana", "x"), Err(UsdbError::Disabled));
    assert!(fake.0.lock().unwrap().sent.is_empty());
}

#[test]
fn session_dropped_logs_in_again_once() {
    let (mut c, fake) = setup(vec![
        ok("home.html"),
        ok("not_logged_in.html"),
        with_cookie(ok("home.html"), "PHPSESSID=s2"),
        ok("gettxt.html"),
    ]);
    c.login("ana", "segredo").unwrap();
    let song = c.txt(101).unwrap();
    assert_eq!(song.tag("ARTIST"), Some("Banda & Cia"));
    assert_eq!(song.tag("title"), Some("Música Um"));
    assert!(song.text.starts_with("#TITLE:"));
    assert!(song.text.contains(": 12 4 4 La<3\nE\n"));
    let w = fake.0.lock().unwrap();
    assert_eq!(w.sent.len(), 4);
    assert_eq!(header(&w.sent[3].1, "cookie"), Some("PHPSESSID=s2"));
    assert!(w.sent[1].1.url.ends_with("link=gettxt&id=101"));
}

#[test]
fn session_dropped_twice_gives_up() {
    let (mut c, _) = setup(vec![
        ok("home.html"),
        ok("not_logged_in.html"),
        ok("home.html"),
        ok("not_logged_in.html"),
    ]);
    c.login("ana", "x").unwrap();
    assert_eq!(c.txt(1), Err(UsdbError::NotLoggedIn));
}

#[test]
fn server_errors_wait_longer_each_time() {
    let (mut c, fake) = setup(vec![status(503), status(502), ok("home.html")]);
    c.login("ana", "x").unwrap();
    assert_eq!(
        fake.0.lock().unwrap().sleeps,
        [Duration::from_secs(2), Duration::from_secs(4)]
    );

    let (mut c, _) = setup(vec![status(503), status(503), status(503)]);
    assert_eq!(c.login("ana", "x"), Err(UsdbError::Server(503)));

    let (mut c, _) = setup(vec![status(429), status(429), status(429)]);
    assert_eq!(c.login("ana", "x"), Err(UsdbError::RateLimited));

    let (mut c, _) = setup(vec![
        Err(UsdbError::Timeout),
        Err(UsdbError::Timeout),
        Err(UsdbError::Timeout),
    ]);
    assert_eq!(c.login("ana", "x"), Err(UsdbError::Timeout));

    let (mut c, fake) = setup(vec![status(404)]);
    assert_eq!(c.login("ana", "x"), Err(UsdbError::Http(404)));
    assert_eq!(fake.0.lock().unwrap().sent.len(), 1, "404 não se repete");
}

#[test]
fn follows_redirect_keeping_the_cookie() {
    let mut moved = with_cookie(status(302), "PHPSESSID=s9").unwrap();
    moved
        .headers
        .push(("location".into(), "index.php?link=home".into()));
    let (mut c, fake) = setup(vec![Ok(moved), ok("home.html")]);
    c.login("ana", "x").unwrap();
    let w = fake.0.lock().unwrap();
    let (_, second) = &w.sent[1];
    assert_eq!(second.method, Method::Get);
    assert_eq!(second.url, "https://usdb.animux.de/index.php?link=home");
    assert_eq!(header(second, "cookie"), Some("PHPSESSID=s9"));
    assert!(w.sent[1].0 - w.sent[0].0 >= Duration::from_secs(1));
}

#[test]
fn download_waits_the_countdown_like_a_browser() {
    let (mut c, fake) = setup(vec![
        ok("home.html"),
        ok("gettxt_countdown.html"),
        ok("gettxt.html"),
    ]);
    c.login("ana", "x").unwrap();
    let mut seen = Vec::new();
    let song = c.txt_with(101, &mut |left| seen.push(left)).unwrap();
    assert_eq!(song.tag("ARTIST"), Some("Banda & Cia"));
    assert_eq!(seen.first(), Some(&25));
    assert_eq!(seen.last(), Some(&0));
    let w = fake.0.lock().unwrap();
    assert_eq!(w.sent[1].1.method, Method::Get);
    assert_eq!(w.sent[2].1.method, Method::Post);
    assert!(w.sent[2].1.form.contains(&("wd".into(), "1".into())));
    // O pedido do .txt sai só depois dos 25 s da página.
    assert!(w.sent[2].0 - w.sent[1].0 >= Duration::from_secs(25));
}

#[test]
fn reads_the_wait_from_the_page() {
    use koq_usdb::site::wait_seconds;
    // A página real: "x" no texto, o número no script (e `time==0` antes do envio NÃO é a espera).
    let real = page("gettxt_countdown.html").replace("time = 25;", "time = 24;");
    assert_eq!(wait_seconds(&real), Some(24));
    assert_eq!(
        wait_seconds(
            "<p>Please wait <b>23</b> seconds. After this period you can download the TXT file.</p>"
        ),
        Some(23)
    );
    // Conta que não precisa esperar: 0.
    assert_eq!(wait_seconds("<script>time = 0;</script>"), Some(0));
    assert_eq!(
        wait_seconds(
            "<script>function wait(){ if (time==0) x(); setTimeout(\"wait()\", 1000); }</script>"
        ),
        None
    );
    assert_eq!(wait_seconds("<p>Bitte warten</p>"), None);
    assert_eq!(koq_usdb::site::DEFAULT_WAIT, 25);
}

#[test]
fn site_changed() {
    let (mut c, _) = setup(vec![
        ok("home.html"),
        ok("gettxt_changed.html"),
        ok("gettxt_changed.html"),
    ]);
    c.login("ana", "x").unwrap();
    assert!(matches!(c.txt(1), Err(UsdbError::SiteChanged(_))));
}

#[test]
fn password_never_shows() {
    let (mut c, fake) = setup(vec![with_cookie(
        ok("home.html"),
        "PHPSESSID=cookie-secreto",
    )]);
    c.login("ana", "segredo").unwrap();
    let shown = format!("{c:?} {:?}", fake.0.lock().unwrap().sent);
    assert!(
        !shown.contains("segredo") && !shown.contains("cookie-secreto"),
        "{shown}"
    );
    c.logout();
    assert_eq!(c.user(), None);
}

#[test]
fn saves_without_overwriting() {
    let dir = std::env::temp_dir().join(format!("koq-usdb-test-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let (mut c, _) = setup(vec![ok("home.html"), ok("gettxt.html")]);
    c.login("ana", "x").unwrap();
    let song = c.txt(101).unwrap();
    let path = save_txt(&dir, &song).unwrap();
    assert!(path.ends_with("Banda & Cia - Música Um/Banda & Cia - Música Um.txt"));
    assert_eq!(std::fs::read_to_string(&path).unwrap(), song.text);
    assert_eq!(save_txt(&dir, &song), Err(UsdbError::AlreadyExists(path)));
    std::fs::remove_dir_all(&dir).unwrap();
}
