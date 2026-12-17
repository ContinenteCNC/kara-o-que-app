"""Compara o núcleo em Rust (koq) com o karaokê em Python, nas gravações que já existem no PC.

    python scripts/compare_python.py D:/Documentos/GitHub/karaoke-project [--quick]

Só lê as gravações e as músicas; os arquivos temporários saem no fim. Nada daqui vai para o repositório.

  .txt     mesmas notas, tempos e sílabas;
  curva    a mesma gravação (FLAC) nos dois: >= 99% dos pontos a menos de 0,01 semitom;
  nota     a mesma gravação, quadro a quadro, com o laço do run_song do karaoke.py: +-1 ponto;
  efeitos  diferença entre os dois sons, em dB abaixo da voz.

A nota salva na gravação também aparece, só para referência: cantando ao vivo os quadros caem em
instantes diferentes, então ela não é reproduzível ponto a ponto.
"""
import bisect
import glob
import json
import math
import os
import subprocess
import sys
import tempfile

import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KOQ = os.path.join(ROOT, "target", "release", "koq.exe" if os.name == "nt" else "koq")
FPS, WIN, GATE_DB = 60.0, 2048, -50


def koq(*args):
    r = subprocess.run([KOQ, *map(str, args)], capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        raise SystemExit(f"koq {args[0]}: {r.stderr.strip()}")
    return r.stdout.strip()


def python_score(k, ep, song, voice, segments, latency, delay, fold):
    """O laço "detecção + pontuação" do run_song, com o relógio a 60 quadros/s exatos."""
    gate = 10 ** (GATE_DB / 20)
    starts, frames = song.pitched_starts, []
    epoch, last_t = 0, None

    def active(t):
        i = bisect.bisect_right(starts, t) - 1
        return song.pitched[i] if i >= 0 and song.pitched[i].t1 > t else None

    def reference(t):
        i = bisect.bisect_right(starts, t) - 1
        if i >= 0 and song.pitched[i].t1 > t:
            return song.pitched[i].pitch
        return song.pitched[min(i + 1, len(song.pitched) - 1)].pitch

    padded = np.concatenate((np.zeros(WIN * 8), voice, np.zeros(WIN * 8)))
    for s, (a, b) in enumerate(segments):
        if s:
            epoch, last_t = epoch + 1, None
        for i in range(int((b - a) / 48000.0 * FPS) + 1):
            now = a / 48000.0 + i / FPS
            end = round((now - latency) * 48000.0) + WIN * 8
            frame = padded[end - WIN: end].astype(np.float64)
            f0 = None
            if float(np.sqrt(np.mean(frame ** 2))) > gate:
                f0, _ = ep.yin_ex(frame, 48000, thresh=0.15)
            t_c, p, hit, note = now - delay, None, False, active(now - delay)
            if f0:
                m = 69 + 12 * math.log2(f0 / 440.0) - 60
                if fold:
                    m += 12 * round((reference(t_c) - m) / 12)
                p = m
                hit = note is not None and abs(m - note.pitch) <= k.HIT_TOL
            dt = 0.0 if last_t is None else min(max(t_c - last_t, 0.0), 0.05)
            if note is not None and dt > 0:
                if note.epoch != epoch:
                    note.epoch, note.got, note.total = epoch, 0.0, 0.0
                w = 2.0 if note.kind == "*" else 1.0
                note.total += dt * w
                note.got += dt * w * hit
            last_t = t_c
            frames.append((math.nan if p is None else p, hit))
    weight = sum((n.t1 - n.t0) * (2.0 if n.kind == "*" else 1.0) for n in song.pitched)
    got = sum(n.got for n in song.pitched)
    return k.profiles.score_from_fraction(got / weight), np.array(frames, float)


def same(a, b, limit=0.01):
    """Fração dos pontos iguais (os dois sem voz, ou a menos de `limit` semitom) e o resto."""
    assert len(a) == len(b), (len(a), len(b))
    both = ~np.isnan(a) & ~np.isnan(b)
    ok = (np.isnan(a) & np.isnan(b)) | (both & (np.abs(a - b) < limit))
    return float(ok.mean()), float(np.abs(a - b)[both].max()) if both.any() else 0.0


def main():
    project, quick = os.path.abspath(sys.argv[1]), "--quick" in sys.argv
    tmp = tempfile.TemporaryDirectory(prefix="koq-compare-", dir=os.path.join(ROOT, "target"))
    os.environ["KARAOKE_DATA"] = tmp.name              # não mexe nos dados do programa
    os.environ["SDL_VIDEODRIVER"] = os.environ["SDL_AUDIODRIVER"] = "dummy"
    sys.path.insert(0, project)
    import extract_pitch as ep
    import karaoke as k
    import voicefx
    csv, wav = os.path.join(tmp.name, "x.csv"), os.path.join(tmp.name, "x.wav")
    failed = []

    def check(ok, what):
        if not ok:
            failed.append(what)
        return "ok   " if ok else "FALHA"

    kinds = {":": "Normal", "*": "Golden", "F": "Freestyle", "R": "Rap", "G": "GoldenRap"}
    folders = [os.path.join(project, "songs"), os.path.join(os.path.dirname(project), "obsoleto")]
    read = 0
    for path in (p for d in folders for p in glob.glob(d + "/**/*.txt", recursive=True)):
        try:
            song = k.parse_song(path)
        except Exception:                               # não é música (instruções, por exemplo)
            continue
        koq("song", path, "--csv", csv)
        rows = [r.split(";", 4) for r in open(csv, encoding="utf-8").read().splitlines()]
        equal = len(rows) == len(song.notes) and all(
            r[0] == kinds[n.kind] and abs(float(r[1]) - n.t0) < 1e-9
            and abs(float(r[2]) - n.t1) < 1e-9 and int(r[3]) == n.pitch
            and r[4] == json.dumps(n.text, ensure_ascii=False).replace("\\u00ad", "\\u{ad}")
            for r, n in zip(rows, song.notes))
        read += 1
        if not equal:
            print(check(False, f".txt {os.path.basename(path)}"), os.path.basename(path))
    print(f".txt: {read} músicas lidas, {len(failed)} diferentes\n")

    print("gravação                                    curva igual  maior dif. | Python   Rust  salva | quadros iguais")
    records = []
    for name in sorted(glob.glob(os.path.join(project, "recordings", "*.json"))):
        meta = json.load(open(name, encoding="utf-8"))
        flac = os.path.join(os.path.dirname(name), meta.get("file") or "")
        if meta.get("score_calc") == 2 and os.path.isfile(flac) and os.path.isfile(meta["song_txt"]):
            records.append((meta, flac))
    for meta, flac in records[-3:] if quick else records:
        label = f"{meta['started_at'][5:16]} {meta['title'][:26]}"
        x, fs = sf.read(flac, dtype="int16")
        assert fs == 48000 and x.ndim == 1
        voice = x.astype(np.float32) / 32768.0
        pc = ep.extract_curve(voice, fs)
        koq("curve", flac, "--csv", csv)
        rust = np.genfromtxt(csv, delimiter=";")
        frac, worst = same(pc.pitch.astype(float), rust[:, 0])

        song = k.parse_song(meta["song_txt"])
        tone = meta.get("transpose") or 0
        segments = [(p, p + n) for p, n in meta["segments"]]     # o JSON guarda posição e duração
        for n in song.notes:
            n.pitch += tone
        latency, delay = meta["latency_applied_ms"] / 1000.0, meta["mic_delay_ms"] / 1000.0
        ref, ref_frames = python_score(k, ep, song, voice, segments, latency, delay,
                                       meta["fold_octave"])
        out = koq("score", meta["song_txt"], "--voice", flac, "--tone", tone, "--csv", csv,
                  "--latency", latency * 1000, "--delay", delay * 1000, "--segments",
                  ",".join(f"{a}-{b}" for a, b in segments),
                  *([] if meta["fold_octave"] else ["--exact-octave"]))
        points = int(out.split()[1])
        frames = np.genfromtxt(csv, delimiter=";")
        equal, _ = same(ref_frames[:, 0], frames[:, 0])
        hits = float((ref_frames[:, 1] == frames[:, 1]).mean())
        good = check(frac >= 0.99 and abs(points - ref) <= 1, label)
        print(f"{good} {label:38} {100 * frac:9.3f}%  {worst:9.6f} | {ref:6d} {points:6d} {meta['score']:6d} | "
              f"{100 * equal:.3f}% altura, {100 * hits:.3f}% acerto")

    print("\nefeitos (diferença entre os dois sons, em dB abaixo da voz com efeito)")
    cases = [dict(), dict(reverb=60, room="igreja", comp=100, low=6, mid=-4, high=5),
             dict(reverb=40, room="sala", comp=0, low=-12, high=12, lowcut=False), dict(reverb=0)]
    for meta, flac in records[-1:] if quick else records[-3:]:
        x, fs = sf.read(flac, dtype="int16")
        data = np.repeat(x[:, None], 2, axis=1)
        for case, gain in zip(cases, (8, 12, 0, 24)):
            p = {**voicefx.DEFAULTS, "on": True, **case}
            track = dict(name="voz", data=data, gain=1.0, cur=1.0, boost=10 ** (gain / 20))
            track["fx"] = k.make_fx(data, fs, p)
            player = k.Player([track], fs, 0.0)
            player.limit_mix = True
            buf, parts = np.zeros((512, 2), np.float32), []
            for _ in range(-(-len(data) // 512)):
                player.render(buf, 512)
                parts.append(buf.copy())
            a = np.concatenate(parts)
            koq("fx", flac, "--wav", wav, "--gain", gain, "--reverb", p["reverb"], "--room", p["room"],
                "--comp", p["comp"], "--low", p["low"], "--mid", p["mid"], "--high", p["high"],
                *([] if p["lowcut"] else ["--no-low-cut"]))
            b, _ = sf.read(wav, dtype="float32")
            diff = 10 * math.log10(float(((a - b) ** 2).mean()) / float((a ** 2).mean()) + 1e-30)
            print(check(diff < -60, f"efeitos {case}"), f"{diff:7.1f} dB", meta["title"][:26], case, f"ganho {gain}")
    print("\nPASSOU" if not failed else f"\nFALHOU: {failed}")
    tmp.cleanup()
    return bool(failed)


if __name__ == "__main__":
    sys.exit(main())
