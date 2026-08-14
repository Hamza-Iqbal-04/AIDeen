// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MemoryEntryImpl _$$MemoryEntryImplFromJson(Map<String, dynamic> json) =>
    _$MemoryEntryImpl(
      id: json['id'] as String,
      chatId: json['chatId'] as String,
      content: json['content'] as String,
      pinned: json['pinned'] as bool? ?? false,
      tokenCount: (json['tokenCount'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$MemoryEntryImplToJson(_$MemoryEntryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chatId': instance.chatId,
      'content': instance.content,
      'pinned': instance.pinned,
      'tokenCount': instance.tokenCount,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
