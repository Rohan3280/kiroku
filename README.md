<p align="right"><b>English</b> &nbsp;|&nbsp; <a href="README.ja.md">日本語</a></p>

# Kiroku 記録

<img src="docs/demo_en.gif" align="right" width="290" alt="Kiroku records a meeting, writes it up, and plays the moment behind a to-do">

**Records a Japanese meeting and writes it up on the phone itself.**

You get the text, a short summary and a to-do list. Tap a to-do and you hear the moment it was said.
After the first download it all works in airplane mode.

- An 89-second meeting was written up in **29 seconds** on a mid-range phone, as in the video.
- In 20 meetings it had never seen, it found **28 of 35 to-dos**, 16 of them completely right.
- The recording **never leaves the phone**.

### Try it

<a href="https://github.com/Rohan3280/kiroku/releases/latest"><img src="docs/qr.png" width="150" alt="QR code to the download page"></a>

Scan this with an Android phone, or open the [download page](https://github.com/Rohan3280/kiroku/releases/latest).
Android will ask before it installs an app from outside the Play Store. On first open, Kiroku downloads its two
models (1.3 GB), so use Wi-Fi.

No meeting at hand? Play a Japanese podcast next to the phone, or open any audio file with Japanese speech.

<br clear="both">

## How it works

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#ffffff", "primaryBorderColor": "#8f1d28", "primaryTextColor": "#241a1b", "lineColor": "#8f1d28"}}}%%
flowchart LR
    mic([Microphone or<br>audio file]) --> cut[Cut at pauses]
    cut --> asr[<b>ReazonSpeech</b><br>speech to text]
    asr --> split[Split into<br>sentences]
    split --> rules[Rules find<br>the to-dos]
    rules --> words[<b>LLM-jp 1.8B</b><br>words each to-do]
    split --> sum[<b>LLM-jp 1.8B</b><br>writes the summary]
    words --> page([Meeting page])
    sum --> page
```

Click a question to open the answer.

<details>
<summary><b>Why do rules find the to-dos, and not the language model?</b></summary>
<br>

I first asked the language model to find them. In my test it missed 3 of 5 and added 7 that were wrong. Rules
can miss a to-do, but they can only point at something that was really said, and they know the exact second. The
model then only turns a found sentence into a short task. If its words stray from what was said, Kiroku shows
the spoken sentence instead.

</details>

<details>
<summary><b>Why is the recording cut at pauses?</b></summary>
<br>

The speech model drops words when a long clip has pauses inside, and makes up words when it hears silence. Kiroku
cuts in the middle of pauses, keeps pieces between 3 and 20 seconds, and skips pieces without sound.

</details>

<details>
<summary><b>How does it fit in a phone's memory?</b></summary>
<br>

Only one model is loaded at a time, and the summary model's KV cache is stored in 8 bits. The KV cache is what the
model remembers of the text it has read. llama.cpp normally keeps it in 16 bits. I compared three sizes on the
phone, and on a laptop checked how the wording of 26 to-dos changed:

| KV cache | Size | Peak memory, summary model only | Writing speed | To-dos worded differently |
|---|---|---|---|---|
| 16-bit | 192 MB | 1355 MB | 11 to 12 tokens/s | |
| **8-bit** | 102 MB | 1268 MB | 12 to 13 tokens/s | 3, small changes |
| 4-bit | 54 MB | 1220 MB | 12 tokens/s | 6, one lost the person's name |

8-bit nearly halves the cache and keeps the names, so Kiroku uses it. I study the same problem for long Japanese
texts in [kv-cache-ja](https://github.com/Rohan3280/kv-cache-ja).

</details>

<details>
<summary><b>What about long meetings?</b></summary>
<br>

The summary model reads about 700 characters at a time. Longer meetings are summed up in parts, and then the parts
are. A 27-minute recording took 4 minutes.

</details>

<details>
<summary><b>Where is what in the code?</b></summary>
<br>

| File | Job |
|---|---|
| [`RecorderService.kt`](app/android/app/src/main/kotlin/cloud/rahulsharma/kiroku/RecorderService.kt) | records in a foreground service, 16 kHz mono |
| [`cut.dart`](app/lib/work/cut.dart) | cuts the recording at pauses and leaves out silence |
| [`hear.dart`](app/lib/work/hear.dart) | runs the speech model in its own isolate |
| [`sentences.dart`](app/lib/text/sentences.dart) | splits text without punctuation into sentences |
| [`todos.dart`](app/lib/text/todos.dart) | finds promises and requests, with the person and the deadline |
| [`words.dart`](app/lib/work/words.dart) | the two prompts, and the checks on what comes back |
| [`kiroku_llm.cpp`](app/android/app/src/main/cpp/kiroku_llm.cpp) | connects Kotlin to llama.cpp |
| [`desk.dart`](app/lib/work/desk.dart) | works through waiting meetings, also after a restart |

</details>

## How good is it

<details>
<summary><b>To-dos:</b> 28 of 35 found, 10 wrong entries</summary>
<br>

On 20 written meetings the rules had never seen, scored once and not tuned afterwards:

| | |
|---|---|
| To-dos in the meetings | 35 |
| Found at the right moment | 28 |
| Also with the right person, deadline and topic | 16 |
| Entries that were not to-dos | 10 |

An AI wrote and labelled those meetings, and no native speaker has checked them. They are also typed text, so
mishearings are not counted here. The meetings are in [`final.json`](tools/meeting/final.json), and `flutter test`
repeats the score.

</details>

<details>
<summary><b>Speech to text:</b> 6 to 10% of characters wrong</summary>
<br>

Cut the same way as in the app:

| Test | Wrong characters |
|---|---|
| FLEURS, 50 recordings of people reading aloud, 11 minutes | 10.2% |
| Made-up meeting read by computer voices, 87 seconds | 6.2% |

</details>

<details>
<summary><b>Speed and memory:</b> about 3 times faster than the meeting, 1.8 GB at the peak</summary>
<br>

On a Motorola Edge 50 Fusion (12 GB of memory):

| Recording | Heard | Model loaded | To-dos | Summary | Total |
|---|---|---|---|---|---|
| Made-up meeting, through the microphone, 89 seconds | 14 s | 4 s | 5 s | 6 s | 29 s |
| The two test meetings repeated, 27 minutes | 138 s | 3 s | 35 s | 64 s | 4 min |

The long recording was measured before the 8-bit cache, which did not slow the model down. Memory peaked at about
1.8 GB on a short meeting.

</details>

## What it gets wrong

- It does not know who is speaking. A name appears on a to-do only when somebody says it.
- Names are recognised by their ending (さん, くん, 課長). A bare surname is missed.
- The summary can be wrong. In one test it said the demo accounts were ready when someone had said "not yet".
  Check it against the text below it.
- Words that sound alike get mixed up: in the test meeting 公開日 (release date) became 公開費 (release cost).
- The rules know standard Japanese. Dialects work less well.
- Android 8.0 or newer only, on a 64-bit phone from about 2018 or later, with about 1.8 GB of memory free.

<details>
<summary><b>Build it yourself</b></summary>
<br>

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

</details>

Kiroku was built with AI help. Everything it uses from others is in [THIRD_PARTY.md](THIRD_PARTY.md). Kiroku's own
code is under the [MIT licence](LICENSE).
