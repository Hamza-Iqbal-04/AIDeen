import 'dart:async';
import 'dart:typed_data';

import 'package:logger/logger.dart';
import 'package:pocket_tts_coreml/pocket_tts_coreml.dart';

import '../tts_engine.dart';
import '../../../utils/voice_logger.dart';

class PocketTtsCoremlRunner implements TtsEngine {
  final _logger = Logger();
  
  bool _isLoaded = false;
  Future<void>? _initFuture;
  String? _lastVoiceId;
  
  @override
  String get engineId => 'pocket_tts_coreml';

  @override
  String get displayName => 'PocketTTS (CoreML)';

  @override
  TtsCapabilities get capabilities => const TtsCapabilities(
        supportsEmotion: false,
        supportsVoiceConversion: false, // The Swift plugin doesn't currently expose arbitrary voice conversion easily
      );

  @override
  bool get isReady => _isLoaded;

  @override
  Stream<TtsLoadProgress> load() async* {
    if (isReady) {
      yield const TtsLoadProgress(phase: TtsLoadPhase.ready, progress: 1.0);
      return;
    }

    yield const TtsLoadProgress(phase: TtsLoadPhase.loading, progress: 0.1);

    _initFuture ??= _doInitialize();

    try {
      await _initFuture;
      yield const TtsLoadProgress(phase: TtsLoadPhase.ready, progress: 1.0);
    } catch (e, st) {
      _initFuture = null; // Allow retry on failure
      _logger.e('[PocketTTS CoreML] Load Error', error: e, stackTrace: st);
      yield TtsLoadProgress(phase: TtsLoadPhase.error, errorMessage: e.toString());
    }
  }

  Future<void> _doInitialize() async {
    _logger.i('[TTS] Initializing PocketTTS...');
    _logger.i('[TTS] Loading CoreML model...');
    VoiceLogger.logEvent('[TTS] Initializing PocketTTS & CoreML models...');
    final initStopwatch = Stopwatch()..start();
    await PocketTtsCoreml.initialize();
    initStopwatch.stop();
    _isLoaded = true;
    _logger.i('[TTS] Initialization complete in ${initStopwatch.elapsedMilliseconds} ms.');
    VoiceLogger.logEvent('[TTS] Initialization complete in ${initStopwatch.elapsedMilliseconds} ms.');
  }

  @override
  Future<void> unload() async {
    // PocketTtsCoreml plugin doesn't have an explicit unload right now
    _isLoaded = false;
    _initFuture = null;
    _lastVoiceId = null;
  }

  @override
  Future<Uint8List> generateEmbedding({
    required String audioPath,
    required String transcript,
  }) async {
    // PocketTTS CoreML uses voiceIds (names), not raw embeddings.
    return Uint8List(0);
  }

  @override
  Future<Uint8List> synthesize({
    required String text,
    required Uint8List speakerEmbedding, 
    double speedFactor = 1.0,
    CancellationToken? cancelToken,
  }) async {
    // Following user instructions to not break the abstraction
    throw UnimplementedError('Call synthesizeWithVoiceId instead for PocketTTS CoreML');
  }

  Map<String, double> _lastSwiftTimings = {};
  Map<String, double> get lastSwiftTimings => _lastSwiftTimings;

  /// Synthesize method that takes the voiceId directly for PocketTTS CoreML
  Future<Uint8List> synthesizeWithVoiceId({
    required String text,
    required String voiceId,
    double speedFactor = 1.0,
  }) async {
    final stopwatch = Stopwatch()..start();

    if (!isReady) {
      throw Exception('PocketTTS CoreML engine is not ready.');
    }

    try {
      final bool modelAlreadyLoaded = _isLoaded;
      final bool voiceAlreadyLoaded = (_lastVoiceId != null && _lastVoiceId == voiceId);

      _logger.i('[TTS] Request received: "$text"');
      _logger.i('[TTS] Model already loaded? ${modelAlreadyLoaded ? "YES" : "NO"}');
      _logger.i('[TTS] Voice already loaded? ${voiceAlreadyLoaded ? "YES" : "NO"}');
      VoiceLogger.logEvent('[TTS] Request received: "$text" (voice: "$voiceId")\n'
          '[TTS] Model already loaded? ${modelAlreadyLoaded ? "YES" : "NO"}\n'
          '[TTS] Voice already loaded? ${voiceAlreadyLoaded ? "YES" : "NO"}');

      if (!voiceAlreadyLoaded) {
        _logger.i('[TTS] Loading voice.safetensors ("$voiceId")...');
        VoiceLogger.logEvent('[TTS] Loading voice.safetensors ("$voiceId")...');
        _lastVoiceId = voiceId;
      }

      _logger.i('[TTS] Beginning synthesis...');
      VoiceLogger.logEvent('[TTS] Beginning synthesis...');

      final resultMap = await PocketTtsCoreml.synthesize(
        text: text, 
        voice: voiceId,
      );

      final audioBytes = resultMap?['audio'] as Uint8List?;
      final timings = resultMap?['timings'] as Map?;
      
      if (timings != null) {
        _lastSwiftTimings = {};
        timings.forEach((key, value) {
          if (key is String && value is num) {
            _lastSwiftTimings[key] = value.toDouble();
          }
        });
      }

      if (audioBytes == null || audioBytes.isEmpty) {
        throw Exception('PocketTTS CoreML returned empty bytes for synthesis.');
      }

      stopwatch.stop();
      _logger.i('[TTS] Synthesis complete.');
      _logger.i('[TTS] Total time: ${stopwatch.elapsedMilliseconds} ms (${audioBytes.length} bytes)');
      VoiceLogger.logEvent('[TTS] Synthesis complete. Total time: ${stopwatch.elapsedMilliseconds} ms (${audioBytes.length} bytes)\n'
          '[TTS] Swift breakdown: $_lastSwiftTimings');
      
      return audioBytes;
    } catch (e) {
      _logger.e('[PocketTTS CoreML] Synthesis failed', error: e);
      rethrow;
    }
  }

  @override
  Stream<Uint8List> synthesizeStream({
    required String text,
    required Uint8List speakerEmbedding,
    double speedFactor = 1.0,
    CancellationToken? cancelToken,
  }) {
    throw UnimplementedError('Streaming not supported for PocketTTS CoreML yet');
  }
}
