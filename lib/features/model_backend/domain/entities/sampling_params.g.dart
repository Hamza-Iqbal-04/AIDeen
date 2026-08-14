// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sampling_params.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SamplingParamsImpl _$$SamplingParamsImplFromJson(Map<String, dynamic> json) =>
    _$SamplingParamsImpl(
      maxTokens: (json['maxTokens'] as num?)?.toInt() ?? 400,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.8,
      topP: (json['topP'] as num?)?.toDouble() ?? 0.9,
      topK: (json['topK'] as num?)?.toInt() ?? 40,
      minP: (json['minP'] as num?)?.toDouble() ?? 0.05,
      repeatPenalty: (json['repeatPenalty'] as num?)?.toDouble() ?? 1.1,
      repeatLastN: (json['repeatLastN'] as num?)?.toInt() ?? 64,
      mirostat: (json['mirostat'] as num?)?.toInt() ?? 0,
      mirostatTau: (json['mirostatTau'] as num?)?.toDouble() ?? 5.0,
      mirostatEta: (json['mirostatEta'] as num?)?.toDouble() ?? 0.1,
      seed: (json['seed'] as num?)?.toInt() ?? -1,
      presetName: json['presetName'] as String? ?? 'Balanced',
    );

Map<String, dynamic> _$$SamplingParamsImplToJson(
  _$SamplingParamsImpl instance,
) => <String, dynamic>{
  'maxTokens': instance.maxTokens,
  'temperature': instance.temperature,
  'topP': instance.topP,
  'topK': instance.topK,
  'minP': instance.minP,
  'repeatPenalty': instance.repeatPenalty,
  'repeatLastN': instance.repeatLastN,
  'mirostat': instance.mirostat,
  'mirostatTau': instance.mirostatTau,
  'mirostatEta': instance.mirostatEta,
  'seed': instance.seed,
  'presetName': instance.presetName,
};
