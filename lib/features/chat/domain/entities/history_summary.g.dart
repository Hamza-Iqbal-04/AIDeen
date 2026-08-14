// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HistorySummaryImpl _$$HistorySummaryImplFromJson(Map<String, dynamic> json) =>
    _$HistorySummaryImpl(
      id: json['id'] as String,
      chatId: json['chatId'] as String,
      content: json['content'] as String,
      tokenCount: (json['tokenCount'] as num).toInt(),
      messagesCompressed: (json['messagesCompressed'] as num).toInt(),
      isManuallyEdited: json['isManuallyEdited'] as bool? ?? false,
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );

Map<String, dynamic> _$$HistorySummaryImplToJson(
  _$HistorySummaryImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'chatId': instance.chatId,
  'content': instance.content,
  'tokenCount': instance.tokenCount,
  'messagesCompressed': instance.messagesCompressed,
  'isManuallyEdited': instance.isManuallyEdited,
  'generatedAt': instance.generatedAt.toIso8601String(),
};
