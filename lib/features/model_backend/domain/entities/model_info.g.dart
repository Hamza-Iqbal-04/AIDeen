// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ModelInfoImpl _$$ModelInfoImplFromJson(Map<String, dynamic> json) =>
    _$ModelInfoImpl(
      path: json['path'] as String,
      name: json['name'] as String,
      fileSize: (json['fileSize'] as num).toInt(),
      quantization: json['quantization'] as String,
      contextSize: (json['contextSize'] as num).toInt(),
      chatTemplateString: json['chatTemplateString'] as String?,
      architecture: json['architecture'] as String?,
      parameterCount: json['parameterCount'] as String?,
      detectedFormat:
          $enumDecodeNullable(_$PromptFormatEnumMap, json['detectedFormat']) ??
          PromptFormat.unknown,
      promptFormatOverride: $enumDecodeNullable(
        _$PromptFormatEnumMap,
        json['promptFormatOverride'],
      ),
      customPromptTemplate: json['customPromptTemplate'] as String?,
    );

Map<String, dynamic> _$$ModelInfoImplToJson(
  _$ModelInfoImpl instance,
) => <String, dynamic>{
  'path': instance.path,
  'name': instance.name,
  'fileSize': instance.fileSize,
  'quantization': instance.quantization,
  'contextSize': instance.contextSize,
  'chatTemplateString': instance.chatTemplateString,
  'architecture': instance.architecture,
  'parameterCount': instance.parameterCount,
  'detectedFormat': _$PromptFormatEnumMap[instance.detectedFormat]!,
  'promptFormatOverride': _$PromptFormatEnumMap[instance.promptFormatOverride],
  'customPromptTemplate': instance.customPromptTemplate,
};

const _$PromptFormatEnumMap = {
  PromptFormat.chatML: 'chatML',
  PromptFormat.llama3: 'llama3',
  PromptFormat.llama2: 'llama2',
  PromptFormat.alpaca: 'alpaca',
  PromptFormat.mistral: 'mistral',
  PromptFormat.custom: 'custom',
  PromptFormat.unknown: 'unknown',
};
