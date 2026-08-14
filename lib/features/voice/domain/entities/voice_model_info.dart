import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_model_info.freezed.dart';
part 'voice_model_info.g.dart';

enum VoiceModelStatus { notDownloaded, downloading, verifying, ready, corrupted }

@freezed
class VoiceModelAsset with _$VoiceModelAsset {
  const factory VoiceModelAsset({
    required String downloadUrl,
    required String localFileName,
    required int fileSizeBytes,
    @Default('') String sha256,
  }) = _VoiceModelAsset;

  factory VoiceModelAsset.fromJson(Map<String, dynamic> json) => _$VoiceModelAssetFromJson(json);
}

@freezed
class VoiceModelInfo with _$VoiceModelInfo {
  const factory VoiceModelInfo({
    required String modelId,
    required String displayName,
    required String category,
    @Default([]) List<VoiceModelAsset> assets,
    @Default(VoiceModelStatus.notDownloaded) VoiceModelStatus status,
    @Default(0.0) double downloadProgress,
  }) = _VoiceModelInfo;

  const VoiceModelInfo._();

  int get totalSizeBytes => assets.fold(0, (sum, a) => sum + a.fileSizeBytes);

  factory VoiceModelInfo.fromJson(Map<String, dynamic> json) => _$VoiceModelInfoFromJson(json);
}
