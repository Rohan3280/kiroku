"""Measures how many characters the speech model gets wrong.

    python tools/speech_test.py

Uses 50 clips of real speech (tools/get_fleurs.py) and the made-up meeting. The audio
is cut the same way as in the app (app/lib/work/cut.dart). Also saves what the model
heard in the meeting, which the app's tests use.
"""
import json
import re
import time
import unicodedata
from pathlib import Path

import numpy as np
import sherpa_onnx
import soundfile

HERE = Path(__file__).parent
MODEL = HERE.parent / "models" / "asr"
RATE, FRAME, PAD = 16000, 480, 4800  # 30 ms frames, 0.3 s of silence around each piece

model = sherpa_onnx.OfflineRecognizer.from_transducer(
    encoder=str(MODEL / "encoder-epoch-99-avg-1.int8.onnx"),
    decoder=str(MODEL / "decoder-epoch-99-avg-1.onnx"),
    joiner=str(MODEL / "joiner-epoch-99-avg-1.onnx"),
    tokens=str(MODEL / "tokens.txt"),
    num_threads=4,
)


def hear(audio):
    stream = model.create_stream()
    stream.accept_waveform(RATE, audio)
    model.decode_stream(stream)
    return stream.result


def cut_at_pauses(audio, pause=0.6, least=3, most=20):
    """The same rules as cutAtPauses in cut.dart."""
    frames = audio[: len(audio) // FRAME * FRAME].reshape(-1, FRAME)
    db = 20 * np.log10(np.sqrt((frames**2).mean(1)) + 1e-6)
    low, mid, high = np.percentile(db, [5, 90, 95], method="nearest")
    if high - low < 6:
        return []
    quiet = low + (mid - low) * 0.3
    pieces, start, still = [], 0, 0
    for i, v in enumerate(db):
        still = still + 1 if v < quiet else 0
        if still * 0.03 >= pause and (i - start) * 0.03 >= least:
            pieces.append((start * FRAME, (i - still // 2) * FRAME))
            start, still = i - still // 2, 0
        elif (i - start) * 0.03 >= most:
            half = start + (i - start) // 2
            at = half + int(np.argmin(db[half:i]))
            pieces.append((start * FRAME, at * FRAME))
            start = at
    pieces.append((start * FRAME, len(audio)))
    return [(a, b) for a, b in pieces if (db[a // FRAME : b // FRAME] >= max(quiet, -65)).sum() >= 3]


def hear_like_the_app(audio):
    silence = np.zeros(PAD, "float32")
    return [(a, b, hear(np.concatenate([silence, audio[a:b], silence]))) for a, b in cut_at_pauses(audio)]


def clean(text):
    return re.sub(r"[\W_]", "", unicodedata.normalize("NFKC", text).lower())


def distance(a, b):
    """How many characters must change to turn a into b."""
    row = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        new = [i]
        for j, y in enumerate(b, 1):
            new.append(min(row[j] + 1, new[-1] + 1, row[j - 1] + (x != y)))
        row = new
    return row[-1]


def read(path):
    audio, rate = soundfile.read(path, dtype="float32")
    assert rate == RATE and audio.ndim == 1, path
    return audio


def main():
    truth = json.loads((HERE / "fleurs" / "truth.json").read_text("utf8"))
    whole = app = letters = 0
    seconds, began = 0.0, time.time()
    for name, text in truth.items():
        audio, want = read(HERE / "fleurs" / name), clean(text)
        seconds += len(audio) / RATE
        letters += len(want)
        whole += distance(want, clean(hear(audio).text))
        app += distance(want, clean("".join(r.text for _, _, r in hear_like_the_app(audio))))
    print(f"{len(truth)} real clips, {seconds:.0f} s: {app / letters:.1%} of characters wrong, cut like the app ({whole / letters:.1%} uncut), {time.time() - began:.0f} s")

    heard = hear_like_the_app(read(HERE / "meeting" / "meeting.wav"))
    want = clean("".join(x["text"] for x in json.loads((HERE / "meeting" / "truth.json").read_text("utf8"))))
    got = clean("".join(r.text for _, _, r in heard))
    print(f"made-up meeting: {distance(want, got) / len(want):.1%} of characters wrong")
    pieces = [
        {"start": a / RATE, "end": b / RATE, "tokens": list(r.tokens), "times": [max(0, round(t - PAD / RATE, 2)) for t in r.timestamps]}
        for a, b, r in heard
    ]
    (HERE / "meeting" / "pieces.json").write_text(json.dumps(pieces, ensure_ascii=False), "utf8")


if __name__ == "__main__":
    main()
