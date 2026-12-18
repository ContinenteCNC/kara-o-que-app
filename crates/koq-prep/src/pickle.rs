//! Mensagens do processo filho do UVR: objetos do Python serializados (pickle).
//!
//! As que mandamos são montadas à mão, porque as classes são do UVR. Nas que chegam, qualquer objeto
//! vira só os dados dele: nada é executado.

use std::collections::HashMap;

/// Um pickle sem o começo e o fim, para montar um dentro do outro.
pub struct Piece(Vec<u8>);

pub fn none() -> Piece {
    Piece(b"N".to_vec())
}

pub fn no() -> Piece {
    Piece(b"\x89".to_vec())
}

pub fn text(s: &str) -> Piece {
    let mut b = vec![b'X'];
    b.extend((s.len() as u32).to_le_bytes());
    b.extend(s.as_bytes());
    Piece(b)
}

#[cfg(test)]
pub fn float(x: f64) -> Piece {
    Piece([b"G".as_slice(), &x.to_be_bytes()].concat())
}

fn joined(open: &[u8], pieces: Vec<Piece>, close: &[u8]) -> Piece {
    let mut b = open.to_vec();
    for p in pieces {
        b.extend(p.0);
    }
    b.extend(close);
    Piece(b)
}

pub fn list(items: Vec<Piece>) -> Piece {
    joined(b"](", items, b"e")
}

pub fn dict(items: Vec<(&str, Piece)>) -> Piece {
    let flat = items.into_iter().flat_map(|(k, v)| [text(k), v]);
    joined(b"}(", flat.collect(), b"u")
}

pub fn tuple(items: Vec<Piece>) -> Piece {
    joined(b"(", items, b"t")
}

/// `module.name(*args)`.
pub fn call(module: &str, name: &str, args: Vec<Piece>) -> Piece {
    joined(format!("c{module}\n{name}\n(").as_bytes(), args, b"tR")
}

/// Pronto para mandar.
pub fn message(p: Piece) -> Vec<u8> {
    joined(b"\x80\x02", vec![p], b".").0
}

#[derive(Debug, PartialEq)]
pub enum Message {
    Console(String),
    Progress(f64),
    /// Pergunta se pode mudar o resultado.
    Confirm,
    /// Pergunta o que fazer com um arquivo que já existe.
    Conflict,
    /// Terminou; o erro, se houve.
    Done(Result<(), String>),
    Other,
}

/// `None` = não é um pickle que dê para ler.
pub fn read(raw: &[u8]) -> Option<Message> {
    let mut reader = Reader {
        raw,
        at: 0,
        nodes: Vec::new(),
        stack: Vec::new(),
        marks: Vec::new(),
        memo: HashMap::new(),
    };
    let top = reader.run()?;
    let Node::Tuple(parts) = reader.node(top) else {
        return None;
    };
    let (kind, value) = (parts.first()?, parts.get(1).map(|i| reader.node(*i)));
    let Node::Text(kind) = reader.node(*kind) else {
        return None;
    };
    Some(match (&**kind, value) {
        ("console", Some(Node::Text(t))) => Message::Console(t.clone()),
        ("progress", Some(Node::Float(p))) => Message::Progress(*p),
        ("progress", Some(Node::Int(p))) => Message::Progress(*p as f64),
        ("confirm", _) => Message::Confirm,
        ("conflict", _) => Message::Conflict,
        ("result", Some(Node::Object { fields, .. })) => {
            let field = |name| fields.iter().rfind(|f| f.0 == name).map(|f| f.1);
            if field("ok").is_some_and(|i| *reader.node(i) == Node::Bool(true)) {
                Message::Done(Ok(()))
            } else {
                let why = field("error").and_then(|e| reader.first_text(e));
                Message::Done(Err(why.unwrap_or("?").to_owned()))
            }
        }
        ("result", _) => Message::Done(Err("?".into())),
        _ => Message::Other,
    })
}

#[derive(Debug, PartialEq)]
enum Node {
    None,
    Bool(bool),
    Int(i64),
    Float(f64),
    Text(String),
    Tuple(Vec<usize>),
    Dict(Vec<(usize, usize)>),
    /// Qualquer outra coisa: objeto, classe, lista, bytes.
    Object {
        args: Vec<usize>,
        fields: Vec<(String, usize)>,
    },
}

struct Reader<'a> {
    raw: &'a [u8],
    at: usize,
    nodes: Vec<Node>,
    stack: Vec<usize>,
    marks: Vec<usize>,
    memo: HashMap<u64, usize>,
}

impl Reader<'_> {
    fn node(&self, i: usize) -> &Node {
        &self.nodes[i]
    }

    /// A mensagem de uma exceção: o primeiro argumento dela.
    fn first_text(&self, i: usize) -> Option<&str> {
        match self.node(i) {
            Node::Object { args, .. } => args.iter().find_map(|a| match self.node(*a) {
                Node::Text(t) => Some(&**t),
                _ => None,
            }),
            _ => None,
        }
    }

    fn take(&mut self, n: usize) -> Option<&[u8]> {
        let part = self.raw.get(self.at..self.at.checked_add(n)?)?;
        self.at += n;
        Some(part)
    }

    /// Um inteiro sem sinal de `n` bytes.
    fn number(&mut self, n: usize) -> Option<u64> {
        let bytes = self.take(n)?;
        Some(bytes.iter().rev().fold(0, |x, b| x << 8 | u64::from(*b)))
    }

    /// Um bloco com o tamanho (de `n` bytes) na frente.
    fn sized(&mut self, n: usize) -> Option<&[u8]> {
        let size = self.number(n)?;
        self.take(usize::try_from(size).ok()?)
    }

    fn line(&mut self) -> Option<()> {
        let n = self.raw.get(self.at..)?.iter().position(|b| *b == b'\n')?;
        self.take(n + 1).map(drop)
    }

    fn push(&mut self, node: Node) {
        self.nodes.push(node);
        self.stack.push(self.nodes.len() - 1);
    }

    fn push_text(&mut self, size: usize) -> Option<()> {
        let text = String::from_utf8_lossy(self.sized(size)?).into_owned();
        self.push(Node::Text(text));
        Some(())
    }

    fn object(&mut self, args: Vec<usize>) {
        self.push(Node::Object {
            args,
            fields: Vec::new(),
        });
    }

    /// Tudo acima da última marca.
    fn marked(&mut self) -> Option<Vec<usize>> {
        let mark = self.marks.pop()?;
        (mark <= self.stack.len()).then(|| self.stack.split_off(mark))
    }

    fn put(&mut self, items: &[usize]) -> Option<()> {
        let top = *self.stack.last()?;
        if let Node::Dict(d) = &mut self.nodes[top] {
            d.extend(items.as_chunks::<2>().0.iter().map(|[k, v]| (*k, *v)));
        }
        Some(())
    }

    /// Os dados de um objeto: um dicionário ou (nada, dicionário).
    fn build(&mut self) -> Option<()> {
        let state = self.stack.pop()?;
        let mut dicts = vec![state];
        if let Node::Tuple(parts) = self.node(state) {
            dicts = parts.clone();
        }
        let mut new = Vec::new();
        for d in dicts {
            if let Node::Dict(items) = self.node(d) {
                for (k, v) in items {
                    if let Node::Text(k) = self.node(*k) {
                        new.push((k.clone(), *v));
                    }
                }
            }
        }
        let top = *self.stack.last()?;
        if let Node::Object { fields, .. } = &mut self.nodes[top] {
            fields.extend(new);
        }
        Some(())
    }

    fn args(&self, i: usize) -> Vec<usize> {
        match self.node(i) {
            Node::Tuple(all) => all.clone(),
            _ => Vec::new(),
        }
    }

    fn run(&mut self) -> Option<usize> {
        loop {
            match self.take(1)?[0] {
                b'.' => return self.stack.pop(),
                0x80 => drop(self.take(1)?), // PROTO
                0x95 => drop(self.take(8)?), // FRAME
                b'(' => self.marks.push(self.stack.len()),
                b'0' => drop(self.stack.pop()?),
                b'1' => drop(self.marked()?),
                b'2' => self.stack.push(*self.stack.last()?),
                b'N' => self.push(Node::None),
                0x88 => self.push(Node::Bool(true)),
                0x89 => self.push(Node::Bool(false)),
                b'K' => {
                    let n = self.number(1)?;
                    self.push(Node::Int(n as i64));
                }
                b'M' => {
                    let n = self.number(2)?;
                    self.push(Node::Int(n as i64));
                }
                b'J' => {
                    let n = self.number(4)? as u32 as i32;
                    self.push(Node::Int(n.into()));
                }
                // LONG1: só os que cabem em 64 bits interessam.
                0x8a => {
                    let bytes = self.sized(1)?;
                    let sign = if bytes.last().is_some_and(|b| *b > 127) {
                        255
                    } else {
                        0
                    };
                    let mut all = [sign; 8];
                    let n = bytes.len().min(8);
                    all[..n].copy_from_slice(&bytes[..n]);
                    self.push(Node::Int(i64::from_le_bytes(all)));
                }
                b'G' => {
                    let bytes = self.take(8)?.try_into().ok()?;
                    self.push(Node::Float(f64::from_be_bytes(bytes)));
                }
                0x8c => self.push_text(1)?,
                b'X' => self.push_text(4)?,
                0x8d => self.push_text(8)?,
                // Bytes e bytearray.
                op @ (b'C' | b'B' | 0x8e | 0x96) => {
                    self.sized(match op {
                        b'C' => 1,
                        b'B' => 4,
                        _ => 8,
                    })?;
                    self.object(Vec::new());
                }
                b')' => self.push(Node::Tuple(Vec::new())),
                op @ 0x85..=0x87 => {
                    let from = self.stack.len().checked_sub(usize::from(op - 0x84))?;
                    let items = self.stack.split_off(from);
                    self.push(Node::Tuple(items));
                }
                b't' => {
                    let items = self.marked()?;
                    self.push(Node::Tuple(items));
                }
                b'}' => self.push(Node::Dict(Vec::new())),
                b's' => {
                    let from = self.stack.len().checked_sub(2)?;
                    let items = self.stack.split_off(from);
                    self.put(&items)?;
                }
                b'u' => {
                    let items = self.marked()?;
                    self.put(&items)?;
                }
                // Listas e conjuntos: o conteúdo não interessa.
                b']' | 0x8f => self.object(Vec::new()),
                b'a' => drop(self.stack.pop()?),
                b'e' | 0x90 => drop(self.marked()?),
                0x91 => {
                    self.marked()?;
                    self.object(Vec::new());
                }
                // Classes e funções, pelo nome.
                b'c' => {
                    self.line()?;
                    self.line()?;
                    self.object(Vec::new());
                }
                0x93 => {
                    self.stack.pop()?;
                    self.stack.pop()?;
                    self.object(Vec::new());
                }
                // REDUCE e NEWOBJ: função ou classe e os argumentos.
                b'R' | 0x81 => {
                    let args = self.stack.pop()?;
                    self.stack.pop()?;
                    self.object(self.args(args));
                }
                0x92 => {
                    self.stack.pop()?;
                    let args = self.stack.pop()?;
                    self.stack.pop()?;
                    self.object(self.args(args));
                }
                b'b' => self.build()?,
                0x94 => {
                    let key = self.memo.len() as u64;
                    self.memo.insert(key, *self.stack.last()?);
                }
                op @ (b'q' | b'r') => {
                    let key = self.number(if op == b'q' { 1 } else { 4 })?;
                    self.memo.insert(key, *self.stack.last()?);
                }
                op @ (b'h' | b'j') => {
                    let key = self.number(if op == b'h' { 1 } else { 4 })?;
                    self.stack.push(*self.memo.get(&key)?);
                }
                _ => return None,
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn bytes(hex: &str) -> Vec<u8> {
        let hex: Vec<u8> = hex.bytes().filter(|b| !b.is_ascii_whitespace()).collect();
        let digit = |b: u8| char::from(b).to_digit(16).unwrap() as u8;
        hex.chunks(2)
            .map(|p| digit(p[0]) << 4 | digit(p[1]))
            .collect()
    }

    #[test]
    fn reads_what_python_writes() {
        // pickle.dumps(x) do Python 3.12.
        for (hex, want) in [
            (
                "80049514000000000000008c07636f6e736f6c65948c044f6cc3a19486942e",
                Message::Console("Olá".into()),
            ),
            (
                "80049517000000000000008c0870726f67726573739447404540000000000086942e",
                Message::Progress(42.5),
            ),
            (
                "80049516000000000000008c07636f6e6669726d947d948c0161944b017386942e",
                Message::Confirm,
            ),
            (
                "80049541000000000000008c06726573756c74948c0175948c01529493942981947d94288c026f6b\
94888c056572726f72944e8c0566696c6573945d94288c0161948c01629465756286942e",
                Message::Done(Ok(())),
            ),
            (
                "80049558000000000000008c06726573756c74948c0175948c01529493942981947d94288c026f6b\
94898c056572726f729468018c01459493948c0f66616c746f75206d656dc3b3726961944a701101\
00869452948c016e944afbffffff756286942e",
                Message::Done(Err("faltou memória".into())),
            ),
            (
                "8004951e00000000000000288c0178948a060000000000014303616263948f94284b014b02907494\
2e",
                Message::Other,
            ),
        ] {
            assert_eq!(read(&bytes(hex)), Some(want));
        }
    }

    #[test]
    fn broken_messages_do_not_break_the_program() {
        let whole = bytes(
            "80049558000000000000008c06726573756c74948c0175948c01529493942981947d94288c026f6b\
94898c056572726f729468018c01459493948c0f66616c746f75206d656dc3b3726961944a701101\
00869452948c016e944afbffffff756286942e",
        );
        for n in 0..whole.len() {
            read(&whole[..n]);
            let mut changed = whole.clone();
            for b in [0, 0x28, 0x62, 0x74, 0x94, 0xff] {
                changed[n] = b;
                read(&changed);
            }
        }
    }

    #[test]
    fn writes_what_python_reads() {
        let m = message(tuple(vec![
            text("é"),
            call("m", "C", vec![dict(vec![("k", list(vec![none()]))]), no()]),
        ]));
        assert_eq!(
            m,
            b"\x80\x02(X\x02\0\0\0\xc3\xa9cm\nC\n(}(X\x01\0\0\0k](Neu\x89tRt."
        );
    }
}
