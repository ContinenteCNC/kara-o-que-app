"""Compara os dados do programa novo (koq) com os do Karaokê em Python, numa CÓPIA dos dados do PC.

    python scripts/compare_data.py D:/Documentos/GitHub/karaoke-project

Confere a importação (cantores, sessões, recordes, repetir sem duplicar), abre as gravações antigas no
novo e, ao contrário, salva cada uma pelo novo e abre no Python. Os dados de verdade são só lidos: no
fim confere que nenhum arquivo deles mudou. Os temporários saem no fim.
"""
import os
import sqlite3
import subprocess
import sys
import tempfile

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KOQ = os.path.join(ROOT, "target", "release", "koq.exe" if os.name == "nt" else "koq")


def koq(*args):
    r = subprocess.run([KOQ, *map(str, args)], capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        raise SystemExit(f"koq {args[0]}: {r.stderr.strip()}")
    return r.stdout.splitlines()


def state(folders):
    return {e.path: (e.stat().st_size, e.stat().st_mtime_ns)
            for d in folders for e in os.scandir(d) if e.is_file()}


def main():
    project = os.path.abspath(sys.argv[1])
    real = os.environ.get("KARAOKE_DATA") or os.path.join(os.environ["APPDATA"], "Karaoke")
    tmp = tempfile.TemporaryDirectory(prefix="koq-data-", dir=os.path.join(ROOT, "target"))
    old, new, saved = (os.path.join(tmp.name, n) for n in ("velho", "novo", "salvas"))
    os.makedirs(old)
    os.environ["KARAOKE_DATA"] = old                     # o Python só enxerga a cópia
    sys.path.insert(0, project)
    import audio_engine as ae
    import profiles
    import recorder

    source = sqlite3.connect(f"file:{real.replace(os.sep, '/')}/karaoke.db?mode=ro", uri=True)
    copy = sqlite3.connect(os.path.join(old, "karaoke.db"))
    source.backup(copy)
    source.close(), copy.close()
    cfg = ae.load_config(os.path.join(real, "config.json"))
    folder, _ = recorder.recordings_settings(cfg)
    cfg.setdefault("recordings", {})["dir"] = folder
    ae.save_config(cfg, os.path.join(old, "config.json"))
    before = state([real, folder])
    failed = []

    def check(ok, what):
        print("ok   " if ok else "FALHA", what)
        if not ok:
            failed.append(what)

    print(koq("import", "--from", old, "--data", new)[0])
    again = koq("import", "--from", old, "--data", new)[0]
    check(again.endswith("0 cantores, 0 sessões, 0 tons e volumes, 0 configurações"), "repetir não duplica")

    python = profiles.Profiles(os.path.join(old, "karaoke.db"))
    history = python.history()

    def text(v):
        return "" if v is None else str(int(v)) if float(v).is_integer() else repr(float(v))

    want = [[r["started_at"], r["user_name"] or "", text(r["score"]), text(r["precision"]),
             text(r["coverage"]), str(r["calc"]), str(r["completed"]), str(r["ranked"]),
             str(r["transpose"]), r["recording_deleted_at"] or "", r["song_txt"]] for r in history]
    got = [line.split(";", 10) for line in koq("history", "--data", new)]
    check(got == want, f"{len(want)} sessões iguais")
    songs = sorted({r["song_txt"] for r in history})
    same = all([r.split(";") for r in koq("top", s, "--data", new)] ==
               [[r["user_name"], str(r["score"]), str(r["transpose"]), r["last_at"]] for r in python.top(s, 8)]
               for s in songs)
    check(same, f"recordes iguais em {len(songs)} músicas")
    both = profiles.Profiles(os.path.join(new, "karaoke.db"))
    check([r["score"] for r in both.history()] == [r["score"] for r in history], "o Python abre o banco novo")
    both.close(), python.close()

    recs = recorder.list_recordings(folder)
    rows = [line.split(";") for line in koq("recordings", "--data", new)]
    check([r[0] for r in rows] == [r["when"] for r in recs[::-1]], f"{len(recs)} gravações antigas listadas")
    problems = {None: "None", "FLAC sumiu": "Some(VoiceMissing)", ".txt da música sumiu": "Some(SongMissing)",
                "instrumental sumiu": "Some(MusicMissing)", "música sumiu": "Some(MusicMissing)"}
    check([r[6] for r in rows] == [problems[recorder.review_problem(r)] for r in recs[::-1]],
          "mesmo diagnóstico de quais dá para ouvir")
    opened = equal = 0
    for r in recs:
        if not os.path.exists(r["flac"]):
            continue
        koq("resave", r["json"], "--dir", saved)
        mine = recorder.list_recordings(saved)[-1]
        back = recorder.resolve_review(mine["flac"], saved)
        koq("resave", mine["json"], "--dir", saved)        # o novo também abre o que ele mesmo salvou
        again = [m for m in recorder.list_recordings(saved) if m["flac"] != mine["flac"]]
        a, fa = recorder.load_voice(r["flac"], 48000)
        b, fb = recorder.load_voice(back["flac"], 48000)
        opened += 1
        keys = ("score", "segments", "transpose", "user", "song_txt", "instrumental", "latency_applied_ms")
        equal += (fa == fb and a.shape == b.shape and np.array_equal(a, b)
                  and all(back["meta"].get(k) == r["meta"].get(k) for k in keys))
        c, _ = recorder.load_voice(again[0]["flac"], 48000)
        equal -= not np.array_equal(b, c)
        recorder.delete_recordings([mine, *again])
    check(opened == equal > 0, f"{opened} gravações salvas pelo novo e abertas no Python, {equal} iguais")
    check(state([real, folder]) == before, "seus dados de verdade não mudaram")
    print("\nPASSOU" if not failed else f"\nFALHOU: {failed}")
    tmp.cleanup()
    return bool(failed)


if __name__ == "__main__":
    sys.exit(main())
