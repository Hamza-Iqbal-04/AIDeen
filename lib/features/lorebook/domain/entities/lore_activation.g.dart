// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lore_activation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LoreActivationImpl _$$LoreActivationImplFromJson(Map<String, dynamic> json) =>
    _$LoreActivationImpl(
      entry: LoreEntry.fromJson(json['entry'] as Map<String, dynamic>),
      matchedKeywords: (json['matchedKeywords'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      tokensConsumed: (json['tokensConsumed'] as num).toInt(),
      isExcluded: json['isExcluded'] as bool,
      exclusionReason: json['exclusionReason'] as String,
    );

Map<String, dynamic> _$$LoreActivationImplToJson(
  _$LoreActivationImpl instance,
) => <String, dynamic>{
  'entry': instance.entry,
  'matchedKeywords': instance.matchedKeywords,
  'tokensConsumed': instance.tokensConsumed,
  'isExcluded': instance.isExcluded,
  'exclusionReason': instance.exclusionReason,
};
