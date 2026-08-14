import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/constants/app_constants.dart';

part 'model_settings.freezed.dart';
part 'model_settings.g.dart';

@freezed
class ModelSettings with _$ModelSettings {
  const factory ModelSettings({
    @Default(AppConstants.defaultContextSize) int contextSize,
    @Default(AppConstants.defaultThreads) int threads,
    @Default(AppConstants.defaultBatchSize) int batchSize,
    @Default(AppConstants.defaultGpuLayers) int gpuLayers,
    double? ropeFreqBase,
    double? ropeFreqScale,
  }) = _ModelSettings;

  factory ModelSettings.fromJson(Map<String, dynamic> json) => _$ModelSettingsFromJson(json);
}
