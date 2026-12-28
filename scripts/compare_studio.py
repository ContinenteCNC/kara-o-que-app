"""Compara a análise em Rust (koq-studio) com o Studio em Python, nas músicas da bancada dele.

    PYTHON_DO_STUDIO scripts/compare_studio.py ../kara-o-que-studio PASTA_TEMPORARIA [--songs N] [--voices N]

Depois: cargo run --release -p koq-studio --example parity -- PASTA_TEMPORARIA
        cargo run --release -p koq-hear --example hear -- PASTA_DOS_MODELOS PASTA_TEMPORARIA letters|whisper [cpu]

Do Studio só lê (o cache da bancada precisa existir). A pasta temporária fica com letras e áudio: fora do repositório.
"""
import argparse
import json
import os
import sys
from multiprocessing import Pool


def export(job):
    i, name, song, voice, out, with_voice = job
    import numpy as np

    from bench import data
    from studio import align, audio, lyrics, notes, ultrastar

    lang = data.lang_of(song)
    lp, vocab = data.emis(name, voice, lang)
    words = ultrastar.to_words(song)
    text = "\n".join(" ".join("".join(s for s, _ in w) for w in line) for line in words)
    lines = lyrics.parse(text, lang)
    syls = align.align(lp, vocab, lines)
    c, second = data.curve(name, voice), data.curve_yin(name, voice)
    recs = notes.build(syls, c, second=second)
    ends = {k for k in range(len(recs)) if k + 1 == len(recs) or recs[k + 1].syl.word != recs[k].syl.word}
    base = os.path.join(out, f"{i:03d}")
    ultrastar.write(base + ".out", notes.to_lines(recs, ends), {"TITLE": "t"}, 400)
    lp.astype("<f4").tofile(base + ".emis")
    np.concatenate([np.asarray(x, "<f8") for x in (c.p, c.conf, c.rms, *second)]).tofile(base + ".curve")
    heard = os.path.join(data.CACHE, name + ".whisper.pkl")
    heard = data.cached(name, "whisper", None) if os.path.exists(heard) else None
    if with_voice or heard is not None:
        audio.load(voice).astype("<f4").tofile(base + ".voice")
    meta = {
        "name": name, "lang": lang, "text": text, "lines": lines, "vocab": vocab, "symbols": lp.shape[1],
        "gate": float(c.gate), "heard": None if heard is None else [[float(a), float(b), t] for a, b, t in heard],
        "syls": [[s.text, s.line, s.word, s.t0, s.tv, s.tc, s.score] for s in syls],
        "notes": [[r.source, float(r.t1), float(r.conf), int(r.rep), int(r.voted),
                   [[float(x) for x in p] for p in r.parts]] for r in recs],
    }
    with open(base + ".json", "w", encoding="utf-8") as f:
        json.dump(meta, f, ensure_ascii=False)
    return name


def main():
    p = argparse.ArgumentParser()
    p.add_argument("studio")
    p.add_argument("out")
    p.add_argument("--songs", type=int, default=1000)
    p.add_argument("--heard", action="store_true", help="só as que o Whisper já transcreveu")
    p.add_argument("--voices", type=int, default=6, help="em quantas a curva também é refeita da voz")
    a = p.parse_args()
    os.makedirs(a.out, exist_ok=True)
    sys.path.insert(0, os.path.abspath(a.studio))
    os.environ["PYTHONPATH"] = os.path.abspath(a.studio)
    from bench import data

    have = [s for s in data.songs() if all(
        os.path.exists(os.path.join(data.CACHE, f"{s[0]}.{k}.pkl")) for k in ("curve", "yin", "emis", *["whisper"] * a.heard))][:a.songs]
    step = max(1, len(have) // max(1, a.voices))
    jobs = [(i, *s, os.path.abspath(a.out), a.voices > 0 and i % step == 0) for i, s in enumerate(have)]
    with Pool(4) as pool:
        for name in pool.imap_unordered(export, jobs):
            print(name, flush=True)


if __name__ == "__main__":
    main()
