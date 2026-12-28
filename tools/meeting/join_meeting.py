"""Join the spoken lines into meeting.wav (16 kHz mono) and note when each line starts."""
import json, sys, pathlib, numpy as np, soundfile as sf
d = pathlib.Path(__file__).parent
lines = json.load(open(d / "script.json", encoding="utf8"))
out, marks, t = [], [], 0
for i, (_, text) in enumerate(lines):
    a, sr = sf.read(d / f"line_{i:02d}.wav", dtype="float32")
    assert len(a) > sr, f"line {i} is empty: that Windows voice does not work here"
    if a.ndim > 1: a = a.mean(1)
    n = int(len(a) * 16000 / sr)
    a = np.interp(np.arange(n) * sr / 16000, np.arange(len(a)), a).astype("float32") if sr != 16000 else a
    marks.append({"start": round(t / 16000, 2), "text": text})
    gap = np.zeros(int(16000 * 0.7), "float32")
    out += [a, gap]; t += len(a) + len(gap)
sf.write(d / "meeting.wav", np.concatenate(out), 16000, subtype="PCM_16")
json.dump(marks, open(d / "truth.json", "w", encoding="utf8"), ensure_ascii=False, indent=1)
print("meeting.wav", round(t / 16000, 1), "s; source rate", sr)
