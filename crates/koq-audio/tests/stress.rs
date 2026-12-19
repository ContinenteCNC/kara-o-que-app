//! Estresse simulado, em todo commit: 30 min por cenário, com blocos, tremor e relógios ruins.

use koq_audio::latency::{analyze, test_signal};
use koq_audio::output::Command;
use koq_audio::sim::{Arrangement, RATE, Scenario, record_song, run};
use std::alloc::{GlobalAlloc, Layout, System};
use std::cell::Cell;

/// Conta alocações da thread do teste, para provar que as callbacks não alocam.
struct Counting;
thread_local!(static ALLOCS: Cell<u64> = const { Cell::new(0) });

// SAFETY: repassa tudo ao alocador do sistema.
unsafe impl GlobalAlloc for Counting {
    unsafe fn alloc(&self, l: Layout) -> *mut u8 {
        let _ = ALLOCS.try_with(|c| c.set(c.get() + 1));
        unsafe { System.alloc(l) }
    }
    unsafe fn dealloc(&self, p: *mut u8, l: Layout) {
        let _ = ALLOCS.try_with(|c| c.set(c.get() + 1));
        unsafe { System.dealloc(p, l) }
    }
}
#[global_allocator]
static A: Counting = Counting;

fn scenarios(arrangement: Arrangement) -> Vec<Scenario> {
    let mut v = Vec::new();
    for (in_block, out_block) in [(480, 480), (480, 256), (256, 480), (256, 256)] {
        for (in_ppm, out_ppm) in [(1000.0, 0.0), (-1000.0, 0.0), (0.0, 0.0)] {
            v.push(Scenario {
                minutes: 30.0,
                in_block,
                out_block,
                jitter_ms: 3.0,
                in_ppm,
                out_ppm,
                arrangement,
            });
        }
    }
    v
}

#[test]
fn thirty_minutes_without_a_fault() {
    for s in scenarios(Arrangement::Koq) {
        let r = run(&s, 1);
        println!("{s:?}\n  {r:?}");
        assert_eq!(r.output_underruns, 0, "{s:?} {r:?}");
        assert_eq!(r.mic_lost, 0, "{s:?} {r:?}");
        assert!(r.align_ms < 0.5, "{s:?} {r:?}");
        assert_eq!(r.clicks, 0, "{s:?} {r:?}");
        // No primeiro minuto o retorno ainda acha a folga; depois, nenhuma falha.
        assert_eq!(r.late_underruns + r.cuts, 0, "{s:?} {r:?}");
        assert!(r.delay_max_ms < 25.0, "{s:?} {r:?}");
    }
}

/// Com os efeitos ao vivo (reverb da igreja, o mais pesado): nem falha nem estalo a mais.
#[test]
fn live_effects_keep_the_monitor_clean() {
    // Os efeitos custam tempo de verdade na simulação: dois cenários de meio minuto (a 5 min por
    // cenário, todos passaram, mas levou 6 min).
    for s in scenarios(Arrangement::KoqFx).into_iter().take(2) {
        let r = run(&Scenario { minutes: 0.5, ..s }, 1);
        println!("{s:?}\n  {r:?}");
        assert_eq!(r.output_underruns, 0, "{s:?} {r:?}");
        assert_eq!(r.clicks, 0, "{s:?} {r:?}");
        assert!(r.delay_max_ms < 25.0, "{s:?} {r:?}");
    }
}

/// O arranjo do Open Karaoke nas mesmas condições: a hipótese do plano para o picote.
#[test]
fn open_karaoke_arrangement_crackles() {
    for s in scenarios(Arrangement::OpenKaraoke) {
        let r = run(&Scenario { minutes: 5.0, ..s }, 1);
        println!("{s:?}\n  {r:?}");
        assert!(r.clicks > 10, "{s:?} {r:?}");
    }
}

#[test]
fn recording_lines_up_after_pause_and_seek() {
    let sig = test_signal(RATE, 30.0, 0.0);
    let dir = std::env::temp_dir().join(format!("koq-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let wav = dir.join("raw.wav");
    let second = u64::from(RATE);
    let events = vec![
        (1.0, Command::Play),
        (8.0, Command::Pause),
        (9.5, Command::Play),
        (15.0, Command::Seek(5 * second)),
        (25.0, Command::Seek(3 * second)),
    ];
    let rec = record_song(&sig.signal, 60.0, (400.0, -600.0), events, &wav).unwrap();
    std::fs::remove_dir_all(&dir).unwrap();
    let r = analyze(&rec, &sig);
    println!("{r:?}");
    assert!(r.ok && r.heard == r.played, "{r:?}");
    assert!(r.ms.abs() < 0.1 && r.max_resid_ms < 0.2, "{r:?}");
}

#[test]
fn callbacks_do_not_allocate() {
    let mut w = koq_audio::wiring::wire(RATE, RATE);
    let track = std::sync::Arc::new(koq_audio::output::Track {
        samples: vec![0.1; 96_000],
    });
    let song = koq_audio::output::Song {
        instrumental: track.clone(),
        vocal: Some(track),
        extra: None,
        looped: true,
    };
    w.control.monitor.set(true, 0.5);
    let (mic, mut out) = ([0.1f32; 960], [0.0f32; 2880]);
    for k in 0..2000u64 {
        match k % 400 {
            0 => drop(w.control.send(Command::Load(song.clone()))),
            1 => drop(w.control.send(Command::Play)),
            200 => drop(w.control.send(Command::Seek(1000))),
            300 => w.control.monitor.set(k % 800 > 400, 0.7),
            _ => {}
        }
        let now = k * 10_000_000;
        let n = if k == 0 { 2880 } else { 960 };
        let before = ALLOCS.get();
        w.input.process(&mic, 2, now, now);
        w.output.process(&mut out[..n], 2, now, now + 20_000_000);
        assert_eq!(ALLOCS.get(), before, "bloco {k}");
        if k % 300 < 250 {
            w.worker.poll(&mut |_| {});
        }
    }
}
