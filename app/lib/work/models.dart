import 'dart:io';

/// The files Kiroku needs once. Each is pinned to one version and checked
/// against its SHA-256 before use.
class ModelFile {
  const ModelFile(this.url, this.name, this.size, this.sha256);
  final String url, name, sha256;
  final int size;
  String path(String folder) => '$folder/models/$name';
  bool ready(String folder) => File(path(folder)).existsSync() && File(path(folder)).lengthSync() == size;
  int have(String folder) {
    final f = File(path(folder)), part = File('${path(folder)}.part');
    return f.existsSync() ? f.lengthSync() : (part.existsSync() ? part.lengthSync() : 0);
  }
}

const _asr = 'https://huggingface.co/reazon-research/reazonspeech-k2-v2/resolve/291488c8151be24d7da4bf7af26e533fad96e407';
const speechFiles = [
  ModelFile('$_asr/tokens.txt', 'tokens.txt', 45754, '2c3ac659818a48a0c04010e0593bbc4d7c8a24a054340b01131499c05fd52def'),
  ModelFile('$_asr/joiner-epoch-99-avg-1.onnx', 'joiner.onnx', 10720115, 'd38a81d1191c9ed6de6a1719503692e07e3e973e2364adde0abae5eaaded1174'),
  ModelFile('$_asr/decoder-epoch-99-avg-1.onnx', 'decoder.onnx', 11767836, '58b18211ae06265466bfa17172dab574df94f76c8bcb61a3640c28ba860e4124'),
  ModelFile('$_asr/encoder-epoch-99-avg-1.int8.onnx', 'encoder.onnx', 154670139, '2c7bd08a8a99f9ddd0d9e458456577b1f6279214e51426f114f9eced44c54e1d'),
];
const summaryFiles = [
  ModelFile(
    'https://huggingface.co/mmnga/llm-jp-3.1-1.8b-instruct4-gguf/resolve/14ddbab20c68d8befdced79bd9daa3d7a1a29376/llm-jp-3.1-1.8b-instruct4-Q4_K_M.gguf',
    'llm-jp-3.1-1.8b.gguf',
    1164239136,
    'e442e3985ba1afd10700e04df2887f81e4c6075f144400d927e7f7d992501632',
  ),
];
bool modelsReady(String folder) => [...speechFiles, ...summaryFiles].every((f) => f.ready(folder));
