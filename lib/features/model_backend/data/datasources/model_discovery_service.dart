import 'dart:io';
import 'package:path/path.dart' as p;
import '../../../../core/utils/file_utils.dart';
import '../../domain/entities/model_info.dart';
import '../models/gguf_metadata_parser.dart';
import '../../domain/entities/prompt_format.dart';

class ModelDiscoveryService {
  /// Scans the platform documents models folder for GGUF files and parses their metadata.
  Future<List<ModelInfo>> discover() async {
    final modelsDir = await FileUtils.getModelsDirectory();
    if (!await modelsDir.exists()) {
      return [];
    }

    final List<ModelInfo> discoveredModels = [];
    final List<FileSystemEntity> entities;
    
    try {
      entities = await modelsDir.list().toList();
    } catch (e) {
      return [];
    }

    for (var entity in entities) {
      if (entity is File && p.extension(entity.path).toLowerCase() == '.gguf') {
        try {
          final rawModelInfo = await GgufMetadataParser.parse(entity.path);
          final template = rawModelInfo.chatTemplateString ?? '';
          PromptFormat detectedFormat = PromptFormat.unknown;
          
          if (template.contains('<|start_header_id|>') || template.contains('<|eot_id|>')) {
            detectedFormat = PromptFormat.llama3;
          } else if (template.contains('<|im_start|>') || template.contains('<|im_end|>')) {
            detectedFormat = PromptFormat.chatML;
          } else if (template.contains('[INST]')) {
            detectedFormat = template.contains('<<SYS>>') ? PromptFormat.llama2 : PromptFormat.mistral;
          } else if (template.contains('### Instruction:')) {
            detectedFormat = PromptFormat.alpaca;
          }

          final modelInfo = rawModelInfo.copyWith(detectedFormat: detectedFormat);
          discoveredModels.add(modelInfo);
        } catch (e) {
          // If metadata parsing fails, construct a bare minimum placeholder ModelInfo
          final stat = await entity.stat();
          final name = p.basenameWithoutExtension(entity.path);
          discoveredModels.add(ModelInfo(
            path: entity.path,
            name: name,
            fileSize: stat.size,
            quantization: 'Unknown',
            contextSize: 4096,
            chatTemplateString: null,
            architecture: null,
            parameterCount: null,
          ));
        }
      }
    }

    // Sort by name case-insensitively
    discoveredModels.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    
    return discoveredModels;
  }
}
