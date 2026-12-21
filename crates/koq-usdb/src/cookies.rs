//! Os cookies da sessão, só em memória (nunca em disco). Um site só, então domínio e caminho não importam.

#[derive(Default, Clone)]
pub struct Jar {
    cookies: Vec<(String, String)>,
}

/// Sem os valores: o cookie da sessão vale tanto quanto a senha enquanto dura.
impl std::fmt::Debug for Jar {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        let names: Vec<&str> = self.cookies.iter().map(|(k, _)| k.as_str()).collect();
        f.debug_struct("Jar").field("names", &names).finish()
    }
}

impl Jar {
    /// Lê um cabeçalho `Set-Cookie`. Valor vazio, `Max-Age=0` ou `deleted` apagam o cookie.
    pub fn store(&mut self, set_cookie: &str) {
        let mut parts = set_cookie.split(';');
        let Some((name, value)) = parts.next().and_then(|p| p.split_once('=')) else {
            return;
        };
        let (name, value) = (name.trim(), value.trim().trim_matches('"'));
        if name.is_empty() {
            return;
        }
        let expired = parts.any(|a| {
            let a = a.trim().to_ascii_lowercase();
            a.strip_prefix("max-age=")
                .is_some_and(|n| n.trim().parse::<i64>().is_ok_and(|n| n <= 0))
        });
        self.cookies.retain(|(k, _)| k != name);
        if !(expired || value.is_empty() || value == "deleted") {
            self.cookies.push((name.to_string(), value.to_string()));
        }
    }

    /// O cabeçalho `Cookie` a mandar, ou nada.
    pub fn header(&self) -> Option<String> {
        (!self.cookies.is_empty()).then(|| {
            self.cookies
                .iter()
                .map(|(k, v)| format!("{k}={v}"))
                .collect::<Vec<_>>()
                .join("; ")
        })
    }

    pub fn clear(&mut self) {
        self.cookies.clear();
    }

    pub fn is_empty(&self) -> bool {
        self.cookies.is_empty()
    }
}

#[cfg(test)]
mod tests {
    use super::Jar;

    #[test]
    fn stores_replaces_and_deletes() {
        let mut jar = Jar::default();
        assert_eq!(jar.header(), None);
        jar.store("PHPSESSID=abc; path=/; HttpOnly");
        jar.store("lang=en");
        assert_eq!(jar.header().unwrap(), "PHPSESSID=abc; lang=en");
        jar.store("PHPSESSID=xyz; path=/");
        assert_eq!(jar.header().unwrap(), "lang=en; PHPSESSID=xyz");
        jar.store("lang=deleted; expires=Thu, 01 Jan 1970 00:00:01 GMT");
        jar.store("PHPSESSID=1; Max-Age=0");
        assert!(jar.is_empty());
        assert!(!format!("{jar:?}").contains("xyz"));
    }
}
