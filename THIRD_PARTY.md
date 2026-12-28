# Third-party work used by Kiroku

| What | Used for | Licence |
|---|---|---|
| [Flutter](https://flutter.dev/) | the app | BSD-3-Clause |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) | running the speech model | Apache-2.0 |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) | running the summary model | MIT |
| [ReazonSpeech k2 v2](https://huggingface.co/reazon-research/reazonspeech-k2-v2) | Japanese speech to text, downloaded by the app | Apache-2.0 |
| [LLM-jp-3.1 1.8B instruct4](https://huggingface.co/llm-jp/llm-jp-3.1-1.8b-instruct4), [GGUF version](https://huggingface.co/mmnga/llm-jp-3.1-1.8b-instruct4-gguf) | wording and summary, downloaded by the app | Apache-2.0 |
| [drift](https://pub.dev/packages/drift) | database | MIT |
| [just_audio](https://pub.dev/packages/just_audio) | playback | MIT |
| [super_sliver_list](https://pub.dev/packages/super_sliver_list) | jumping to a line in a long transcript | MIT |
| [lucide_icons_flutter](https://pub.dev/packages/lucide_icons_flutter) | icons | MIT, icons ISC |
| [Zen Kaku Gothic New](https://fonts.google.com/specimen/Zen+Kaku+Gothic+New), [Shippori Mincho](https://fonts.google.com/specimen/Shippori+Mincho) | fonts, licence files in `app/assets/fonts/` | OFL-1.1 |
| [FLEURS](https://huggingface.co/datasets/google/fleurs) | 50 Japanese clips for measuring, fetched by `tools/get_fleurs.py` | CC BY 4.0 |

The made-up meeting is read aloud by the Japanese voices built into Windows. The audio is not in the repo;
`tools/meeting/speak_meeting.ps1` and `join_meeting.py` make it again.
