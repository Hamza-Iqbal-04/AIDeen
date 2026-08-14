// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_statistics.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SessionStatisticsImpl _$$SessionStatisticsImplFromJson(
  Map<String, dynamic> json,
) => _$SessionStatisticsImpl(
  promptTokens: (json['promptTokens'] as num?)?.toInt() ?? 0,
  systemTokens: (json['systemTokens'] as num?)?.toInt() ?? 0,
  historyTokens: (json['historyTokens'] as num?)?.toInt() ?? 0,
  knowledgeTokens: (json['knowledgeTokens'] as num?)?.toInt() ?? 0,
  memoryTokens: (json['memoryTokens'] as num?)?.toInt() ?? 0,
  timeToFirstToken: json['timeToFirstToken'] == null
      ? Duration.zero
      : Duration(microseconds: (json['timeToFirstToken'] as num).toInt()),
  tokensPerSecond: (json['tokensPerSecond'] as num?)?.toDouble() ?? 0.0,
  contextUsagePercent: (json['contextUsagePercent'] as num?)?.toDouble() ?? 0.0,
  contextLimit: (json['contextLimit'] as num?)?.toInt() ?? 4096,
  modelName: json['modelName'] as String? ?? 'None',
  quantization: json['quantization'] as String? ?? 'N/A',
  activeLoreEntries: (json['activeLoreEntries'] as num?)?.toInt() ?? 0,
  totalMessages: (json['totalMessages'] as num?)?.toInt() ?? 0,
  liveMessages: (json['liveMessages'] as num?)?.toInt() ?? 0,
  truncatedMessages: (json['truncatedMessages'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$$SessionStatisticsImplToJson(
  _$SessionStatisticsImpl instance,
) => <String, dynamic>{
  'promptTokens': instance.promptTokens,
  'systemTokens': instance.systemTokens,
  'historyTokens': instance.historyTokens,
  'knowledgeTokens': instance.knowledgeTokens,
  'memoryTokens': instance.memoryTokens,
  'timeToFirstToken': instance.timeToFirstToken.inMicroseconds,
  'tokensPerSecond': instance.tokensPerSecond,
  'contextUsagePercent': instance.contextUsagePercent,
  'contextLimit': instance.contextLimit,
  'modelName': instance.modelName,
  'quantization': instance.quantization,
  'activeLoreEntries': instance.activeLoreEntries,
  'totalMessages': instance.totalMessages,
  'liveMessages': instance.liveMessages,
  'truncatedMessages': instance.truncatedMessages,
};
