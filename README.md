# Kiroku

Kiroku (記録, "record") records a Japanese meeting and writes it up on the phone itself: the text, a short
summary and a to-do list. Tap a to-do to hear the moment it was said. After the first download it works
without internet, even in airplane mode.

![Kiroku: the list of meetings, recording, and a finished meeting](docs/screens.png)

## What it does

- Records with the screen off or another app open, or opens an audio file you already have.
- Turns Japanese speech into text, with the time of every line.
- Lists who promised what and by when, and writes a one- or two-sentence summary.
- Lets you correct a line or a to-do, rename or delete a meeting, and share it as text.
- Shows its own words in English or Japanese. The Japanese was translated by AI.

Recordings never leave the phone. The internet is used once, to download the two models (1.3 GB).

## How it works

```
microphone ─ WAV file ─ cut at pauses ─ ReazonSpeech ─ sentences ─ rules find the to-dos ─ LLM-jp words them
                                                                └─ LLM-jp writes the summary
```

| File | Job |
|---|---|
| `app/android/.../RecorderService.kt` | records in a foreground service, 16 kHz mono |
| `app/lib/work/cut.dart` | cuts the recording at pauses and leaves out silence |
| `app/lib/work/hear.dart` | runs the speech model in its own isolate |
| `app/lib/text/sentences.dart` | splits text without punctuation into sentences |
| `app/lib/text/todos.dart` | finds promises and requests, with the person and the deadline |
| `app/lib/work/words.dart` | the two prompts, and the checks on what comes back |
| `app/android/.../kiroku_llm.cpp` | connects Kotlin to llama.cpp |
| `app/lib/work/desk.dart` | works through waiting meetings, also after a restart |

**Why rules find the to-dos.** I first asked the language model to find them. In my test
it missed 3 of 5 and added 7 that were wrong. Rules can miss a to-do, but they can only point at
something that was really said, and they know the exact second. The model then only turns a found sentence
into a short task. If its words stray from what was said, Kiroku shows the spoken sentence instead.

**Why the recording is cut at pauses.** The speech model drops words when a long clip has pauses inside,
and makes up words when it hears silence. Kiroku cuts in the middle of pauses, keeps pieces between 3 and
20 seconds, and skips pieces without sound.

**Long meetings.** The summary model reads about 700 characters at a time. Longer meetings are summed up
in parts, and then the parts are.

**Why the KV cache is 8-bit.** The KV cache is what the summary model remembers of the text it has read.
llama.cpp normally keeps it in 16 bits. I compared three sizes on the phone, and on a laptop checked how the
wording of 26 to-dos changed:

| KV cache | Size | Peak memory, summary model only | Writing speed | To-dos worded differently |
|---|---|---|---|---|
| 16-bit | 192 MB | 1355 MB | 11 to 12 tokens/s | |
| **8-bit** | 102 MB | 1268 MB | 12 to 13 tokens/s | 3, small changes |
| 4-bit | 54 MB | 1220 MB | 12 tokens/s | 6, one lost the person's name |

8-bit saves most of the memory and keeps the names, so Kiroku uses it. I study the same problem for long
Japanese texts in [kv-cache-ja](https://github.com/Rohan3280/kv-cache-ja).

## How good is it

**Speech to text**, share of characters that were wrong, cut the same way as in the app:

| Test | Wrong characters |
|---|---|
| FLEURS, 50 recordings of people reading aloud, 11 minutes | 10.2% |
| Made-up meeting read by computer voices, 87 seconds | 6.2% |

**To-dos**, on 20 written meetings the rules had never seen, scored once and not tuned afterwards:

| | |
|---|---|
| To-dos in the meetings | 35 |
| Found at the right moment | 28 |
| Also with the right person, deadline and topic | 16 |
| Entries that were not to-dos | 10 |

An AI wrote and labelled those meetings, and no native speaker has checked them. They are also typed text, so
mishearings are not counted here. The meetings are in `tools/meeting/final.json`, and `flutter test` repeats the score.

**Speed and memory**, on a Motorola Edge 50 Fusion (12 GB of memory):

| Recording | Heard | Model loaded | To-dos | Summary | Total |
|---|---|---|---|---|---|
| Made-up meeting, 87 seconds | 13 s | 3 s | 4 s | 7 s | 27 s |
| The two test meetings repeated, 27 minutes | 138 s | 3 s | 35 s | 64 s | 4 min |

These times are from before the 8-bit cache, which did not slow the model down. With it, memory peaked at
about 1.8 GB on the 87-second meeting. Most of that is the summary model, which is
only loaded after the speech model is done.

## Limits

- Android only, 8.0 or newer. The summary needs a 64-bit phone from about 2018 or later, with about 1.8 GB of memory free.
- It does not know who is speaking. A name appears on a to-do only when somebody says it.
- Names are recognised by their ending (さん, くん, 課長). A bare surname is missed.
- The summary can be wrong. In one test it said the demo accounts were ready when someone had said "not yet".
  Check it against the text below it.
- Words that sound alike get mixed up: in the test meeting 公開日 (release date) became 公開費 (release cost).
- The rules know standard Japanese. Dialects work less well.

## Build it

Needs Flutter 3.44, the Android SDK with NDK 28.2 and CMake 3.22.

```
git clone --depth 1 --branch v1.2.0 https://github.com/ggml-org/llama.cpp third_party/llama.cpp
cd app
flutter test
flutter build apk
```

To repeat the speech measurement, put the four speech files listed in `app/lib/work/models.dart` in
`models/asr/` under their original names, then:

```
python -m venv tools/.venv
tools/.venv/Scripts/pip install sherpa-onnx numpy soundfile
tools/.venv/Scripts/python tools/get_fleurs.py
tools/.venv/Scripts/python tools/speech_test.py
```

Kiroku was built with AI help. Everything it uses from others is in [THIRD_PARTY.md](THIRD_PARTY.md).

Kiroku's own code is under the [MIT licence](LICENSE).
