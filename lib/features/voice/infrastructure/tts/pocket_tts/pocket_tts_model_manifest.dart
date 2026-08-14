class PocketTtsModelManifest {
  static const String version = '2026-01-26';
  static const String archiveUrl = 'https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-pocket-tts-int8-2026-01-26.tar.bz2';
  static const String archiveFilename = 'sherpa-onnx-pocket-tts-int8-2026-01-26.tar.bz2';
  
  // The directory name inside the tar archive
  static const String extractedFolderName = 'sherpa-onnx-pocket-tts-int8-2026-01-26';

  // Files relative to the extracted folder
  static const List<String> requiredFiles = [
    'lm_main.int8.onnx',
    'lm_flow.int8.onnx',
    'encoder.onnx',
    'decoder.int8.onnx',
    'text_conditioner.onnx',
    'vocab.json',
    'token_scores.json',
  ];
}
