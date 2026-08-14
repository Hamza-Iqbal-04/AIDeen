import 'dart:io';
import 'package:path/path.dart' as p;
import 'fast_gguf_parser.dart';
import '../../domain/entities/model_info.dart';

class GgufMetadataParser {
  GgufMetadataParser._();

  /// Parses GGUF file headers at [filePath] and maps them to a [ModelInfo] entity.
  static Future<ModelInfo> parse(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Model file does not exist: $filePath');
    }

    final String basename = p.basename(filePath);
    final name = p.basenameWithoutExtension(filePath);
    final fileSize = await file.length();

    // Parse the actual GGUF metadata extremely fast via Isolate
    final metadata = await parseGgufMetadataFast(filePath);
    
    // Infer quantization from filename
    final quantization = _inferQuantizationFromFilename(basename);

    // Infer parameter count from filename
    final parameterCount = _inferParamCountFromFilename(basename);
    
    final chatTemplate = metadata['tokenizer.chat_template'] as String?;
    final contextSize = (metadata['llama.context_length'] as int?) ?? 4096;
    final architecture = metadata['general.architecture'] as String?;

    return ModelInfo(
      path: filePath,
      name: name,
      fileSize: fileSize,
      quantization: quantization,
      contextSize: contextSize,
      chatTemplateString: chatTemplate,
      architecture: architecture,
      parameterCount: parameterCount,
    );
  }

  static String _inferQuantizationFromFilename(String filename) {
    final lower = filename.toLowerCase();
    final RegExp regex = RegExp(r'(q[0-9]_[k0-9_a-z]+|iq[0-9]_[a-z0-9_]+|f16|f32)');
    final match = regex.firstMatch(lower);
    if (match != null) {
      return match.group(0)!.toUpperCase();
    }
    return 'Unknown';
  }

  static String? _inferParamCountFromFilename(String filename) {
    final lower = filename.toLowerCase();
    final RegExp regex = RegExp(r'[-_]([0-9]+(?:\.[0-9]+)?)[bB][-_]?');
    final match = regex.firstMatch(lower);
    if (match != null) {
      return '${match.group(1)}B';
    }
    return null;
  }
}
