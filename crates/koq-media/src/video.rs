//! Vídeo MP4 (H.264 e AAC) de quadros prontos e de um WAV. Quem comprime é o `ffmpeg`, chamado por fora.

use koq_platform::Tool;
use std::io::{Read, Write};
use std::path::Path;
use std::process::{ChildStdin, Command, Stdio};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

/// Do preferido ao último recurso; vale o primeiro que funcionar neste PC. O ffmpeg do UVR não tem o libx264, e o
/// `h264_nvenc` dele exige um driver recente da NVIDIA; o `h264_mf` é o do próprio Windows.
const ENCODERS: [(&str, &[&str]); 4] = [
    ("libx264", &["-preset", "veryfast", "-crf", "20"]),
    ("h264_nvenc", &["-cq", "21", "-b:v", "0"]),
    ("h264_mf", &[]),
    ("libopenh264", &[]),
];

/// Sem opção de qualidade, a taxa: 8 Mbit/s em 1920x1080 a 60 quadros, e na proporção nos outros tamanhos.
fn bitrate(s: Shape) -> String {
    let pixels = u64::from(s.width) * u64::from(s.height) * u64::from(s.fps);
    (pixels * 8_000_000 / (1920 * 1080 * 60)).to_string()
}

/// Depois do último quadro, o ffmpeg só termina o som e arruma o arquivo.
const ENDING: Duration = Duration::from_secs(120);

type Res<T> = Result<T, String>;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Shape {
    pub width: u32,
    pub height: u32,
    pub fps: u32,
}

impl Shape {
    /// Bytes de um quadro RGBA.
    pub fn bytes(self) -> usize {
        4 * self.width as usize * self.height as usize
    }
}

fn quiet(ffmpeg: &Path) -> Command {
    let mut c = Command::new(ffmpeg);
    c.args(["-hide_banner", "-nostdin", "-loglevel", "error", "-nostats"]);
    c
}

/// Um quadro de teste: o ffmpeg pode ter sido feito sem o codificador, e o PC pode não ter a placa dele.
fn works(ffmpeg: &Path, encoder: &str) -> bool {
    let mut c = quiet(ffmpeg);
    c.args(["-f", "lavfi", "-i", "color=black:s=640x360:r=30:d=0.2"])
        .args(["-pix_fmt", "yuv420p", "-c:v", encoder])
        .args(["-f", "null", "-"])
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null());
    let Ok(mut tool) = Tool::spawn(&mut c) else {
        return false;
    };
    tool.child().wait().is_ok_and(|s| s.success())
}

/// Um vídeo sendo comprimido. Se sair de uso antes de [`VideoWriter::finish`], o ffmpeg para e o arquivo fica pela
/// metade.
pub struct VideoWriter {
    // Fechada antes de o ffmpeg ser encerrado.
    frames: Option<ChildStdin>,
    tool: Tool,
    complaints: Option<JoinHandle<String>>,
    shape: Shape,
}

impl VideoWriter {
    /// `sound`: um WAV que começa junto com o primeiro quadro.
    pub fn start(ffmpeg: &Path, sound: &Path, out: &Path, shape: Shape) -> Res<Self> {
        let encoder = ENCODERS.iter().find(|e| works(ffmpeg, e.0));
        let (encoder, options) = encoder.ok_or("o ffmpeg não tem um codificador H.264")?;
        let Shape { width, height, fps } = shape;
        let rate = bitrate(shape);
        let mut c = quiet(ffmpeg);
        c.args(["-y", "-f", "rawvideo", "-pix_fmt", "rgba"])
            .args(["-s", &format!("{width}x{height}")])
            .args(["-framerate", &fps.to_string(), "-i", "pipe:0", "-i"])
            .arg(sound)
            .args(["-map", "0:v", "-map", "1:a"])
            // Sem dizer a matriz, o ffmpeg usa a da TV antiga e as cores mudam um pouco.
            .args([
                "-vf",
                "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p,\
                 setparams=range=tv:color_primaries=bt709:color_trc=bt709:colorspace=bt709",
            ])
            .args(["-c:v", encoder])
            .args(if options.is_empty() {
                vec!["-b:v", &rate]
            } else {
                options.to_vec()
            })
            // Nem todo codificador (o do Windows, por exemplo) escreve no vídeo que cores são estas.
            .args([
                "-bsf:v",
                "h264_metadata=colour_primaries=1:transfer_characteristics=1:\
                 matrix_coefficients=1:video_full_range_flag=0",
            ])
            // Um quadro inteiro a cada 2 s: dá para avançar no vídeo sem esperar.
            .args(["-g", &(2 * fps).to_string()])
            .args(["-c:a", "aac", "-b:a", "256k"])
            .args(["-movflags", "+faststart", "-f", "mp4"])
            .arg(out)
            .stdin(Stdio::piped())
            .stdout(Stdio::null())
            .stderr(Stdio::piped());
        let mut tool = Tool::spawn(&mut c).map_err(|e| e.to_string())?;
        let frames = tool.child().stdin.take();
        let mut errors = tool.child().stderr.take().ok_or("sem a saída do ffmpeg")?;
        let complaints = std::thread::spawn(move || {
            let mut all = Vec::new();
            let _ = errors.read_to_end(&mut all);
            String::from_utf8_lossy(&all).trim().to_owned()
        });
        Ok(Self {
            frames,
            tool,
            complaints: Some(complaints),
            shape,
        })
    }

    /// O próximo quadro, em RGBA. Espera o ffmpeg dar conta dos anteriores.
    pub fn frame(&mut self, rgba: &[u8]) -> Res<()> {
        if rgba.len() != self.shape.bytes() {
            return Err(format!("quadro de {} bytes", rgba.len()));
        }
        let pipe = self.frames.as_mut().ok_or("o vídeo já terminou")?;
        match pipe.write_all(rgba) {
            Ok(()) => Ok(()),
            Err(e) => Err(self.why(&e.to_string())),
        }
    }

    pub fn finish(mut self) -> Res<()> {
        drop(self.frames.take());
        let start = Instant::now();
        loop {
            match self.tool.finished().map_err(|e| e.to_string())? {
                Some(s) if s.success() => return Ok(()),
                Some(s) => return Err(self.why(&s.to_string())),
                None if start.elapsed() > ENDING => return Err("o ffmpeg não terminou".into()),
                None => std::thread::sleep(Duration::from_millis(20)),
            }
        }
    }

    /// O que o ffmpeg disse antes de parar.
    fn why(&mut self, otherwise: &str) -> String {
        drop(self.frames.take());
        let _ = self.tool.child().kill();
        let said = self.complaints.take().and_then(|t| t.join().ok());
        let said = said.unwrap_or_default();
        // As últimas linhas dizem o quê e onde.
        let lines: Vec<&str> = said.lines().collect();
        let last = lines[lines.len().saturating_sub(3)..].join(" ");
        format!(
            "ffmpeg: {}",
            if last.is_empty() { otherwise } else { &last }
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::decode::load_stereo;
    use crate::export::Writer;

    /// Só roda onde houver um `ffmpeg` no PATH (o do UVR fica fora dele).
    #[test]
    fn picture_and_sound_stay_together() {
        let ffmpeg = Path::new("ffmpeg");
        if Command::new(ffmpeg).arg("-version").output().is_err() {
            return;
        }
        let dir = std::env::temp_dir().join(format!("koq-video-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let (sound, out) = (dir.join("a.wav"), dir.join("ç.mp4"));
        // 2 s de silêncio com um estouro em 1 s; a imagem fica branca no mesmo instante.
        let mut x = vec![0.0f32; 2 * 96_000];
        x[2 * 48_000..2 * 48_480].fill(0.5);
        let mut w = Writer::wav(&sound, 48_000).unwrap();
        w.write(&x).unwrap();
        w.finish().unwrap();
        let shape = Shape {
            width: 320,
            height: 180,
            fps: 60,
        };
        let mut v = VideoWriter::start(ffmpeg, &sound, &out, shape).unwrap();
        for i in 0..120 {
            let light = if i < 60 { 0 } else { 255 };
            v.frame(&vec![light; shape.bytes()]).unwrap();
        }
        assert!(v.frame(&[0; 4]).is_err());
        v.finish().unwrap();

        let y = load_stereo(&out, 48_000).unwrap();
        let loud = y.iter().position(|v| v.abs() > 0.2).unwrap() / 2;
        assert!(loud.abs_diff(48_000) < 1_500, "{loud}");
        let gray = Command::new(ffmpeg)
            .args(["-v", "error", "-i"])
            .arg(&out)
            .args([
                "-vf",
                "scale=1:1",
                "-pix_fmt",
                "gray",
                "-f",
                "rawvideo",
                "-",
            ])
            .output()
            .unwrap()
            .stdout;
        assert_eq!(gray.len(), 120);
        assert!(gray[59] < 40 && gray[60] > 200, "{} {}", gray[59], gray[60]);
        let about = Command::new(ffmpeg).arg("-i").arg(&out).output().unwrap();
        let about = String::from_utf8_lossy(&about.stderr).into_owned();
        assert!(about.contains("yuv420p(tv, bt709"), "{about}");
        std::fs::remove_dir_all(&dir).unwrap();
    }

    #[test]
    fn a_bad_sound_says_why() {
        let ffmpeg = Path::new("ffmpeg");
        if Command::new(ffmpeg).arg("-version").output().is_err() {
            return;
        }
        let shape = Shape {
            width: 64,
            height: 64,
            fps: 30,
        };
        let out = std::env::temp_dir().join(format!("koq-video-x-{}.mp4", std::process::id()));
        let missing = Path::new("nada.wav");
        let mut v = VideoWriter::start(ffmpeg, missing, &out, shape).unwrap();
        let sent = (0..1000).try_for_each(|_| v.frame(&vec![0; shape.bytes()]));
        let e = sent.and_then(|()| v.finish()).unwrap_err();
        assert!(e.contains("nada.wav"), "{e}");
    }
}
