//! `config.json`: as mesmas seções e chaves do Karaokê 1.x. Chave desconhecida é mantida.

use crate::{Result, write_atomic};
use serde::Serialize;
use serde::de::DeserializeOwned;
use serde_json::{Map, Value};
use std::path::{Path, PathBuf};

#[derive(Clone)]
pub struct Config {
    path: PathBuf,
    pub(crate) map: Map<String, Value>,
}

impl Config {
    /// Sem arquivo, ou com um que não dá para ler, vale tudo padrão.
    pub fn open(path: &Path) -> Self {
        Self {
            path: path.to_owned(),
            map: read(path).unwrap_or_default(),
        }
    }

    /// Valor de `section.key`; `None` se faltar ou for de outro tipo.
    pub fn get<T: DeserializeOwned>(&self, section: &str, key: &str) -> Option<T> {
        let value = self.map.get(section)?.get(key)?;
        serde_json::from_value(value.clone()).ok()
    }

    /// Guarda na hora. Relê o arquivo antes, para não apagar o que outra parte do programa gravou.
    pub fn set(&mut self, section: &str, key: &str, value: impl Serialize) -> Result<()> {
        let value = serde_json::to_value(value)?;
        self.update(|map| {
            let section = map
                .entry(section)
                .or_insert_with(|| Value::Object(Map::new()));
            if !section.is_object() {
                *section = Value::Object(Map::new());
            }
            section[key] = value;
        })
    }

    pub(crate) fn update(&mut self, change: impl FnOnce(&mut Map<String, Value>)) -> Result<()> {
        match read(&self.path) {
            Some(map) => self.map = map,
            // Arquivo estragado: fica ao lado, em vez de sumir por baixo do novo.
            None if self.path.exists() => {
                std::fs::copy(&self.path, self.path.with_extension("json.estragado"))?;
            }
            None => {}
        }
        change(&mut self.map);
        write_atomic(&self.path, &serde_json::to_vec_pretty(&self.map)?)
    }
}

fn read(path: &Path) -> Option<Map<String, Value>> {
    let bytes = std::fs::read(path).ok()?;
    serde_json::from_slice(bytes.strip_prefix(b"\xEF\xBB\xBF").unwrap_or(&bytes)).ok()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::tests::Folder;

    #[test]
    fn keeps_what_it_does_not_know() {
        let dir = Folder::new("config");
        let path = dir.path.join("config.json");
        std::fs::write(&path, r#"{"mic": {"gate_db": -50, "novo": [1]}, "x": 3}"#).unwrap();
        let mut a = Config::open(&path);
        let mut b = Config::open(&path);
        assert_eq!(a.get::<f64>("mic", "gate_db"), Some(-50.0));
        assert_eq!(a.get::<String>("mic", "gate_db"), None);
        a.set("mic", "yin", 0.2).unwrap();
        b.set("ui", "lang", "pt").unwrap();
        let c = Config::open(&path);
        assert_eq!(c.get("mic", "yin"), Some(0.2));
        assert_eq!(c.get("mic", "novo"), Some(vec![1]));
        assert_eq!(c.get("ui", "lang"), Some("pt".to_owned()));
        assert_eq!(c.map["x"], 3);
    }

    #[test]
    fn a_broken_file_is_set_aside() {
        let dir = Folder::new("config-broken");
        let path = dir.path.join("config.json");
        std::fs::write(&path, "{\"mic\": ").unwrap();
        let mut c = Config::open(&path);
        assert_eq!(c.get::<f64>("mic", "yin"), None);
        c.set("mic", "yin", 0.1).unwrap();
        assert_eq!(Config::open(&path).get("mic", "yin"), Some(0.1));
        assert!(dir.path.join("config.json.estragado").exists());
    }
}
