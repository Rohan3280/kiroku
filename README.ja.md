<p align="right"><a href="README.md">English</a> &nbsp;|&nbsp; <b>日本語</b></p>

# Kiroku 記録

<img src="docs/demo_ja.gif" align="right" width="290" alt="会議を録音してまとめ、やることを押すとその場面が再生される">

**日本語の会議を録音し、スマホの中だけで文字とメモにまとめるAndroidアプリです。**

文字起こし、短い要約、やることリストができます。やることを押すと、その発言があった場面を再生します。最初のダウンロードが終われば、機内モードでもすべて動きます。

- 89秒の会議を、ミドルレンジのスマホで**29秒**でまとめました（動画の会議です）。
- 初めて見る20件の会議で、やること**35件中28件**を見つけました。うち16件は内容もすべて正解です。
- 録音データは**スマホの外に出ません**。

### 使ってみる

<a href="https://github.com/Rohan3280/kiroku/releases/latest"><img src="docs/qr.png" width="150" alt="ダウンロードページのQRコード"></a>

Androidスマホで読み取るか、[ダウンロードページ](https://github.com/Rohan3280/kiroku/releases/latest)を開いてください。Playストア以外からのインストールなので、Androidの確認画面が出ます。初回にモデルを2つ（1.3 GB）ダウンロードするため、Wi-Fiをおすすめします。

会議がなければ、日本語のポッドキャストをスマホの近くで流すか、日本語の音声ファイルを開いてみてください。

<br clear="both">

## 仕組み

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#ffffff", "primaryBorderColor": "#8f1d28", "primaryTextColor": "#241a1b", "lineColor": "#8f1d28"}}}%%
flowchart LR
    mic([マイク または<br>音声ファイル]) --> cut[無音の位置で<br>区切る]
    cut --> asr[<b>ReazonSpeech</b><br>文字起こし]
    asr --> split[文に分ける]
    split --> rules[ルールで<br>やることを探す]
    rules --> words[<b>LLM-jp 1.8B</b><br>短い言葉に直す]
    split --> sum[<b>LLM-jp 1.8B</b><br>要約を書く]
    words --> page([会議のページ])
    sum --> page
```

質問を押すと答えが開きます。

<details>
<summary><b>なぜ言語モデルではなく、ルールでやることを探すのか</b></summary>
<br>

最初は言語モデルに探させましたが、テストでは5件中3件を見落とし、間違いを7件加えました。ルールは見落とすことはあっても、実際の発言しか指さず、その時刻も正確にわかります。モデルの仕事は、見つけた文を短く言い直すことだけです。言い直した内容が発言から外れたときは、元の発言をそのまま表示します。

</details>

<details>
<summary><b>なぜ無音の位置で区切るのか</b></summary>
<br>

音声認識モデルは、長い音声の途中に無音があると言葉を落とし、無音だけの部分では言葉を作り出してしまいます。そこで無音の真ん中で区切り、長さを3〜20秒にそろえ、音のない部分は飛ばします。

</details>

<details>
<summary><b>スマホのメモリにどう収めているのか</b></summary>
<br>

モデルは同時に1つしか読み込まず、要約モデルのKVキャッシュは8ビットで持ちます。KVキャッシュは、モデルが読んだ文章を覚えておく場所です。llama.cppの標準は16ビットです。3種類の大きさをスマホで比べ、やること26件の言葉の変化はパソコンで調べました。

| KVキャッシュ | 大きさ | 最大メモリ（要約モデルのみ） | 書く速さ | 言葉が変わったやること |
|---|---|---|---|---|
| 16ビット | 192 MB | 1355 MB | 11〜12トークン/秒 | |
| **8ビット** | 102 MB | 1268 MB | 12〜13トークン/秒 | 3件（小さな違い） |
| 4ビット | 54 MB | 1220 MB | 12トークン/秒 | 6件（1件は人の名前が消えた） |

8ビットならキャッシュがほぼ半分になり、名前も残るため、これを採用しました。長い日本語の文章での同じ問題を[kv-cache-ja](https://github.com/Rohan3280/kv-cache-ja)で研究しています。

</details>

<details>
<summary><b>長い会議はどうするのか</b></summary>
<br>

要約モデルが一度に読むのは約700文字です。長い会議は部分ごとに要約し、最後にその要約をまとめます。27分の録音は4分で終わりました。

</details>

<details>
<summary><b>コードのどこに何があるか</b></summary>
<br>

| ファイル | 役割 |
|---|---|
| [`RecorderService.kt`](app/android/app/src/main/kotlin/cloud/rahulsharma/kiroku/RecorderService.kt) | フォアグラウンドサービスで録音（16 kHz、モノラル） |
| [`cut.dart`](app/lib/work/cut.dart) | 無音の位置で区切り、無音を除く |
| [`hear.dart`](app/lib/work/hear.dart) | 音声認識モデルを専用のisolateで動かす |
| [`sentences.dart`](app/lib/text/sentences.dart) | 句読点のない文字列を文に分ける |
| [`todos.dart`](app/lib/text/todos.dart) | 約束と依頼を、担当者と期限つきで見つける |
| [`words.dart`](app/lib/work/words.dart) | 2つのプロンプトと、返ってきた文の確認 |
| [`kiroku_llm.cpp`](app/android/app/src/main/cpp/kiroku_llm.cpp) | Kotlinとllama.cppをつなぐ |
| [`desk.dart`](app/lib/work/desk.dart) | 待っている会議を順に処理し、再起動後も続ける |

</details>

## どのくらい正確か

<details>
<summary><b>やること：</b>35件中28件を発見、間違いは10件</summary>
<br>

ルールが初めて見る20件の会議文で一度だけ採点し、その後は調整していません。

| | |
|---|---|
| 会議の中のやること | 35 |
| 正しい場面で見つけた | 28 |
| 担当者、期限、内容もすべて正解 | 16 |
| やることではなかったもの | 10 |

会議文と正解はAIが作ったもので、日本語を母語とする人の確認は受けていません。入力は文字なので、聞き間違いの影響も含みません。会議文は[`final.json`](tools/meeting/final.json)にあり、`flutter test`で同じ採点ができます。

</details>

<details>
<summary><b>文字起こし：</b>間違えた文字は6〜10%</summary>
<br>

アプリと同じ方法で区切って測りました。

| テスト | 間違えた文字 |
|---|---|
| FLEURS（人が読み上げた50件、11分） | 10.2% |
| 合成音声で読み上げた架空の会議（87秒） | 6.2% |

</details>

<details>
<summary><b>速さとメモリ：</b>会議の約3倍の速さ、最大1.8 GB</summary>
<br>

Motorola Edge 50 Fusion（メモリ12 GB）で測りました。

| 録音 | 文字起こし | モデルの読み込み | やること | 要約 | 合計 |
|---|---|---|---|---|---|
| マイクで録音した架空の会議、89秒 | 14秒 | 4秒 | 5秒 | 6秒 | 29秒 |
| 2つの会議を繰り返した27分 | 138秒 | 3秒 | 35秒 | 64秒 | 4分 |

27分の録音は8ビットのキャッシュにする前の値ですが、変更後もモデルの速さは落ちませんでした。最大メモリは、短い会議で約1.8 GBでした。

</details>

## 苦手なこと

- 誰が話しているかはわかりません。やることに名前が付くのは、誰かがその名前を口にしたときだけです。
- 名前は「さん」「くん」「課長」などで見分けます。呼び捨ての名字は見落とします。
- 要約は間違えることがあります。あるテストでは「まだ」と言ったデモ用アカウントを、用意済みと書きました。下の文字起こしと見比べてください。
- 音の似た言葉を取り違えます。テストの会議では「公開日」が「公開費」になりました。
- ルールは標準語向けです。方言ではうまくいかないことがあります。
- Android 8.0以降の64ビット機（2018年ごろ以降）で、約1.8 GBの空きメモリが必要です。

<details>
<summary><b>自分でビルドする</b></summary>
<br>

Flutter 3.44、Android SDK（NDK 28.2）、CMake 3.22が必要です。

```
git clone --depth 1 --branch v1.2.0 https://github.com/ggml-org/llama.cpp third_party/llama.cpp
cd app
flutter test
flutter build apk
```

文字起こしの測定をやり直すには、`app/lib/work/models.dart`にある音声認識の4つのファイルを、元の名前のまま`models/asr/`に置いてから実行します。

```
python -m venv tools/.venv
tools/.venv/Scripts/pip install sherpa-onnx numpy soundfile
tools/.venv/Scripts/python tools/get_fleurs.py
tools/.venv/Scripts/python tools/speech_test.py
```

</details>

KirokuはAIの助けを借りて作りました。このページとアプリの日本語もAIによる翻訳です。使っている外部のものは[THIRD_PARTY.md](THIRD_PARTY.md)にまとめています。Kiroku自体のコードは[MITライセンス](LICENSE)です。
