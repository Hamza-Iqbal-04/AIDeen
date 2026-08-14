// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ModelSettingsImpl _$$ModelSettingsImplFromJson(
  Map<String, dynamic> json,
) => _$ModelSettingsImpl(
  contextSize:
      (json['contextSize'] as num?)?.toInt() ?? AppConstants.defaultContextSize,
  threads: (json['threads'] as num?)?.toInt() ?? AppConstants.defaultThreads,
  batchSize:
      (json['batchSize'] as num?)?.toInt() ?? AppConstants.defaultBatchSize,
  gpuLayers:
      (json['gpuLayers'] as num?)?.toInt() ?? AppConstants.defaultGpuLayers,
  ropeFreqBase: (json['ropeFreqBase'] as num?)?.toDouble(),
  ropeFreqScale: (json['ropeFreqScale'] as num?)?.toDouble(),
);

Map<String, dynamic> _$$ModelSettingsImplToJson(_$ModelSettingsImpl instance) =>
    <String, dynamic>{
      'contextSize': instance.contextSize,
      'threads': instance.threads,
      'batchSize': instance.batchSize,
      'gpuLayers': instance.gpuLayers,
      'ropeFreqBase': instance.ropeFreqBase,
      'ropeFreqScale': instance.ropeFreqScale,
    };
