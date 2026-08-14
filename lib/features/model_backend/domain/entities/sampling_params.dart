import 'package:freezed_annotation/freezed_annotation.dart';

part 'sampling_params.freezed.dart';
part 'sampling_params.g.dart';

@freezed
class SamplingParams with _$SamplingParams {
  const factory SamplingParams({
    @Default(400) int maxTokens,
    @Default(0.8) double temperature,
    @Default(0.9) double topP,
    @Default(40) int topK,
    @Default(0.05) double minP,
    @Default(1.1) double repeatPenalty,
    @Default(64) int repeatLastN,
    @Default(0) int mirostat, // 0 = disabled, 1 = mirostat, 2 = mirostat v2
    @Default(5.0) double mirostatTau,
    @Default(0.1) double mirostatEta,
    @Default(-1) int seed,
    @Default('Balanced') String presetName,
  }) = _SamplingParams;

  factory SamplingParams.fromJson(Map<String, dynamic> json) => _$SamplingParamsFromJson(json);
}
