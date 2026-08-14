import 'package:freezed_annotation/freezed_annotation.dart';
import 'prompt_format.dart';

part 'model_info.freezed.dart';
part 'model_info.g.dart';

@freezed
class ModelInfo with _$ModelInfo {
  const factory ModelInfo({
    required String path,
    required String name,
    required int fileSize,
    required String quantization,
    required int contextSize,
    String? chatTemplateString,
    String? architecture,
    String? parameterCount,
    @Default(PromptFormat.unknown) PromptFormat detectedFormat,
    PromptFormat? promptFormatOverride,
    String? customPromptTemplate,
  }) = _ModelInfo;

  factory ModelInfo.fromJson(Map<String, dynamic> json) => _$ModelInfoFromJson(json);
}
