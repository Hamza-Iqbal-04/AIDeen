// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PrivacySettingsImpl _$$PrivacySettingsImplFromJson(
  Map<String, dynamic> json,
) => _$PrivacySettingsImpl(
  id: json['id'] as String,
  mode:
      $enumDecodeNullable(_$PrivacyModeEnumMap, json['mode']) ??
      PrivacyMode.privateOnly,
  userAcknowledgedWebDisclosure:
      json['userAcknowledgedWebDisclosure'] as bool? ?? false,
  lastModeChangeAt: json['lastModeChangeAt'] == null
      ? null
      : DateTime.parse(json['lastModeChangeAt'] as String),
  configuredSearchProvider: json['configuredSearchProvider'] as String?,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$$PrivacySettingsImplToJson(
  _$PrivacySettingsImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'mode': _$PrivacyModeEnumMap[instance.mode]!,
  'userAcknowledgedWebDisclosure': instance.userAcknowledgedWebDisclosure,
  'lastModeChangeAt': instance.lastModeChangeAt?.toIso8601String(),
  'configuredSearchProvider': instance.configuredSearchProvider,
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$PrivacyModeEnumMap = {
  PrivacyMode.privateOnly: 'privateOnly',
  PrivacyMode.askBeforeWeb: 'askBeforeWeb',
  PrivacyMode.webEnabled: 'webEnabled',
};
