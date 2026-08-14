// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChatMessageImpl _$$ChatMessageImplFromJson(Map<String, dynamic> json) =>
    _$ChatMessageImpl(
      id: json['id'] as String,
      chatId: json['chatId'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      tokenCount: (json['tokenCount'] as num).toInt(),
      isSummary: json['isSummary'] as bool? ?? false,
      storyKnowledgeProcessed:
          json['storyKnowledgeProcessed'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$ChatMessageImplToJson(_$ChatMessageImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chatId': instance.chatId,
      'role': instance.role,
      'content': instance.content,
      'tokenCount': instance.tokenCount,
      'isSummary': instance.isSummary,
      'storyKnowledgeProcessed': instance.storyKnowledgeProcessed,
      'createdAt': instance.createdAt.toIso8601String(),
    };
