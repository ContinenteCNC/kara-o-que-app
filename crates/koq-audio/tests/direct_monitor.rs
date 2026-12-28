//! Retorno no exclusivo e no ASIO por muito tempo: a voz tem de sair tão limpa no fim quanto no começo.

use koq_audio::monitor::Slack;
use koq_audio::sim::Rng;
use koq_audio::wiring::wire_with;

const RATE: f64 = 48_000.0;
const TONE: f64 = 1000.0;

/// Pior amostra que sobra depois de um filtro que anula o tom (dB abaixo dele). A correção de velocidade, que muda o
/// tom em centésimos de semitom, quase não passa; chiado e estalo passam inteiros.
fn dirt(x: &[f32]) -> f64 {
    let k = 2.0 * (std::f64::consts::TAU * TONE / RATE).cos();
    let v = |i: usize| f64::from(x[i]);
    let worst = (2..x.len()).map(|i| (v(i) - k * v(i - 1) + v(i - 2)).abs());
    20.0 * (worst.fold(1e-9, f64::max) / 0.5).log10()
}

/// Pior segundo depois do primeiro, e as falhas. `ppm`: quanto o relógio da saída corre além do do microfone.
fn worst(block: usize, slack: Slack, ppm: f64, minutes: f64) -> (f64, u32) {
    let mut w = wire_with(48_000, 48_000, slack);
    w.control.monitor.set(true, 1.0);
    let mut rng = Rng::new(3);
    let (mut voice, mut out) = (vec![0.0f32; 2 * block], vec![0.0f32; 2 * block]);
    let (mut sung, mut heard) = (0u64, Vec::new());
    let period = block as f64 / RATE;
    let (mut mic_at, mut out_at) = (period, period + if ppm == 0.0 { 0.0 } else { 0.4 * period });
    let mut worst = f64::MIN;
    let mut seconds = 0;
    while out_at < 60.0 * minutes {
        // As duas pontas são atendidas pela mesma thread, na ordem em que o aviso chega.
        if mic_at <= out_at {
            for f in voice.as_chunks_mut::<2>().0 {
                let a = std::f64::consts::TAU * TONE * (sung % 48_000) as f64 / RATE;
                *f = [0.5 * a.sin() as f32; 2];
                sung += 1;
            }
            let now = ((mic_at + rng.range(0.0, 0.0002)) * 1e9) as u64;
            w.input.process(&voice, 2, now, now);
            w.worker.poll(&mut |_| ());
            mic_at += period;
        } else {
            let now = ((out_at + rng.range(0.0002, 0.0004)) * 1e9) as u64;
            w.output.process(&mut out, 2, now, now);
            heard.extend(out.as_chunks::<2>().0.iter().map(|f| f[0]));
            out_at += period / (1.0 + ppm * 1e-6);
            if heard.len() >= 48_000 {
                seconds += 1;
                if seconds > 3 {
                    worst = worst.max(dirt(&heard));
                }
                heard.clear();
            }
        }
    }
    use koq_audio::faults::Fault::*;
    let f = &w.control.faults;
    (
        worst,
        (f.count(MonitorUnderrun) + f.count(MonitorCut)) as u32,
    )
}

#[test]
fn stays_clean() {
    for block in [64, 96, 128, 512] {
        let (dirt, faults) = worst(block, Slack::ASIO, 0.0, 10.0);
        assert!(
            dirt < -80.0 && faults == 0,
            "asio {block}: {dirt} dB, {faults}"
        );
    }
    for ppm in [-150.0, -30.0, 30.0, 150.0] {
        let (dirt, faults) = worst(144, Slack::EXCLUSIVE, ppm, 10.0);
        assert!(
            dirt < -80.0 && faults == 0,
            "exclusivo {ppm}: {dirt} dB, {faults}"
        );
    }
}
