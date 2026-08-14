// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lore_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LoreEntryImpl _$$LoreEntryImplFromJson(Map<String, dynamic> json) =>
    _$LoreEntryImpl(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      keywords: (json['keywords'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      secondaryKeywords: (json['secondaryKeywords'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      priority: (json['priority'] as num?)?.toInt() ?? 10,
      insertionOrder: (json['insertionOrder'] as num?)?.toInt() ?? 0,
      tokenCount: (json['tokenCount'] as num?)?.toInt() ?? 0,
      enabled: json['enabled'] as bool? ?? true,
      isConstant: json['isConstant'] as bool? ?? false,
      caseSensitive: json['caseSensitive'] as bool? ?? false,
      wholeWord: json['wholeWord'] as bool? ?? false,
      useRegex: json['useRegex'] as bool? ?? false,
      recursive: json['recursive'] as bool? ?? false,
      characterId: json['characterId'] as String?,
    );

Map<String, dynamic> _$$LoreEntryImplToJson(_$LoreEntryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'bookId': instance.bookId,
      'title': instance.title,
      'content': instance.content,
      'keywords': instance.keywords,
      'secondaryKeywords': instance.secondaryKeywords,
      'priority': instance.priority,
      'insertionOrder': instance.insertionOrder,
      'tokenCount': instance.tokenCount,
      'enabled': instance.enabled,
      'isConstant': instance.isConstant,
      'caseSensitive': instance.caseSensitive,
      'wholeWord': instance.wholeWord,
      'useRegex': instance.useRegex,
      'recursive': instance.recursive,
      'characterId': instance.characterId,
    };
