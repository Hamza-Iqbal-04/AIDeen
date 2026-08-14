import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'tts_engine.freezed.dart';

@freezed
class TtsCapabilities with _$TtsCapabilities {
  const factory TtsCapabilities({
    @Default(false) bool supportsStreaming,
    @Default(false) bool supportsEmotion,
    @Default(false) bool supportsMultipleSpeakers,
    @Default(false) bool supportsVoiceConversion,
    @Default(false) bool supportsSSML,
  }) = _TtsCapabilities;
}

@freezed
class TtsLoadProgress with _$TtsLoadProgress {
  const factory TtsLoadProgress({
    required TtsLoadPhase phase,
    @Default(0.0) double progress,
    String? errorMessage,
  }) = _TtsLoadProgress;
}

enum TtsLoadPhase { loading, ready, error }

class CancellationToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
  
  void throwIfCancelled() {
    if (_cancelled) throw Exception('Cancelled');
  }
}

abstract class TtsEngine {
  String get engineId;
  String get displayName;
  TtsCapabilities get capabilities;
  bool get isReady;

  Stream<TtsLoadProgress> load();
  Future<void> unload();

  Future<Uint8List> generateEmbedding({
    required String audioPath,
    required String transcript,
  });

  Future<Uint8List> synthesize({
    required String text,
    required Uint8List speakerEmbedding,
    double speedFactor = 1.0,
    CancellationToken? cancelToken,
  });

  Stream<Uint8List> synthesizeStream({
    required String text,
    required Uint8List speakerEmbedding,
    double speedFactor = 1.0,
    CancellationToken? cancelToken,
  });
}
