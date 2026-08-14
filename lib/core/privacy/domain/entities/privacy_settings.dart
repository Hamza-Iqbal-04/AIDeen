import 'package:freezed_annotation/freezed_annotation.dart';

part 'privacy_settings.freezed.dart';
part 'privacy_settings.g.dart';

enum PrivacyMode {
  privateOnly,
  askBeforeWeb,
  webEnabled
}

@freezed
class PrivacySettings with _$PrivacySettings {
  const factory PrivacySettings({
    required String id,
    @Default(PrivacyMode.privateOnly) PrivacyMode mode,
    @Default(false) bool userAcknowledgedWebDisclosure,
    DateTime? lastModeChangeAt,
    String? configuredSearchProvider,
    required DateTime updatedAt,
  }) = _PrivacySettings;

  factory PrivacySettings.fromJson(Map<String, dynamic> json) => _$PrivacySettingsFromJson(json);
}
