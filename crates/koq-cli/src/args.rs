//! Opções `--nome valor` e `--nome`, o bastante para um comando de medição.

pub struct Args(Vec<String>);

/// Opções sem valor; as outras sempre pedem um.
const FLAGS: [&str; 4] = ["loopback", "no-monitor", "exact-octave", "no-low-cut"];

impl Args {
    /// Recusa opção que não existe no comando, para um erro de digitação não virar medida errada.
    pub fn new(args: Vec<String>, known: &[&str]) -> Result<Self, String> {
        let mut it = args.iter();
        while let Some(a) = it.next() {
            let Some(name) = a.strip_prefix("--") else {
                continue;
            };
            if !known.contains(&name) {
                return Err(format!("opção desconhecida: {a}"));
            }
            if !FLAGS.contains(&name) && it.next().is_none() {
                return Err(format!("falta o valor de {a}"));
            }
        }
        Ok(Self(args))
    }

    fn find(&self, name: &str) -> Option<usize> {
        self.0
            .iter()
            .position(|a| a.strip_prefix("--") == Some(name))
    }

    pub fn has(&self, name: &str) -> bool {
        self.find(name).is_some()
    }

    pub fn get(&self, name: &str) -> Option<String> {
        self.0.get(self.find(name)? + 1).cloned()
    }

    pub fn number(&self, name: &str) -> Result<Option<f64>, String> {
        self.get(name)
            .map(|v| v.parse().map_err(|_| format!("--{name}: {v} não é número")))
            .transpose()
    }

    /// Primeiro argumento, se não for uma opção.
    pub fn first(&self) -> Option<&str> {
        self.0
            .first()
            .map(|s| &**s)
            .filter(|s| !s.starts_with("--"))
    }
}
