// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_model_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VoiceModelAssetImpl _$$VoiceModelAssetImplFromJson(
  Map<String, dynamic> json,
) => _$VoiceModelAssetImpl(
  downloadUrl: json['downloadUrl'] as String,
  localFileName: json['localFileName'] as String,
  fileSizeBytes: (json['fileSizeBytes'] as num).toInt(),
  sha256: json['sha256'] as String? ?? '',
);

Map<String, dynamic> _$$VoiceModelAssetImplToJson(
  _$VoiceModelAssetImpl instance,
) => <String, dynamic>{
  'downloadUrl': instance.downloadUrl,
  'localFileName': instance.localFileName,
  'fileSizeBytes': instance.fileSizeBytes,
  'sha256': instance.sha256,
};

_$VoiceModelInfoImpl _$$VoiceModelInfoImplFromJson(Map<String, dynamic> json) =>
    _$VoiceModelInfoImpl(
      modelId: json['modelId'] as String,
      displayName: json['displayName'] as String,
      category: json['category'] as String,
      assets:
          (json['assets'] as List<dynamic>?)
              ?.map((e) => VoiceModelAsset.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      status:
          $enumDecodeNullable(_$VoiceModelStatusEnumMap, json['status']) ??
          VoiceModelStatus.notDownloaded,
      downloadProgress: (json['downloadProgress'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$VoiceModelInfoImplToJson(
  _$VoiceModelInfoImpl instance,
) => <String, dynamic>{
  'modelId': instance.modelId,
  'displayName': instance.displayName,
  'category': instance.category,
  'assets': instance.assets,
  'status': _$VoiceModelStatusEnumMap[instance.status]!,
  'downloadProgress': instance.downloadProgress,
};

const _$VoiceModelStatusEnumMap = {
  VoiceModelStatus.notDownloaded: 'notDownloaded',
  VoiceModelStatus.downloading: 'downloading',
  VoiceModelStatus.verifying: 'verifying',
  VoiceModelStatus.ready: 'ready',
  VoiceModelStatus.corrupted: 'corrupted',
};
