// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HistoryStateImpl _$$HistoryStateImplFromJson(Map<String, dynamic> json) =>
    _$HistoryStateImpl(
      liveMessages: (json['liveMessages'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      removedMessages: (json['removedMessages'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      compressedSummary: json['compressedSummary'] == null
          ? null
          : HistorySummary.fromJson(
              json['compressedSummary'] as Map<String, dynamic>,
            ),
      liveTokenCount: (json['liveTokenCount'] as num).toInt(),
      compressedTokenCount: (json['compressedTokenCount'] as num).toInt(),
      totalHistoryMessages: (json['totalHistoryMessages'] as num).toInt(),
      liveMessageCount: (json['liveMessageCount'] as num).toInt(),
      removedMessageCount: (json['removedMessageCount'] as num).toInt(),
    );

Map<String, dynamic> _$$HistoryStateImplToJson(_$HistoryStateImpl instance) =>
    <String, dynamic>{
      'liveMessages': instance.liveMessages,
      'removedMessages': instance.removedMessages,
      'compressedSummary': instance.compressedSummary,
      'liveTokenCount': instance.liveTokenCount,
      'compressedTokenCount': instance.compressedTokenCount,
      'totalHistoryMessages': instance.totalHistoryMessages,
      'liveMessageCount': instance.liveMessageCount,
      'removedMessageCount': instance.removedMessageCount,
    };
