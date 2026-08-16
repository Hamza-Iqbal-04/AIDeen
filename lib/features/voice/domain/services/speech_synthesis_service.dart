import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../infrastructure/tts/tts_engine_registry.dart';
import '../../infrastructure/tts/pocket_tts/pocket_tts_coreml_runner.dart';
import '../repositories/voice_repository.dart';
import '../entities/voice_profile.dart';
import '../../presentation/providers/voice_providers.dart';
import '../../utils/voice_logger.dart';

import '../utils/adaptive_chunker.dart';
import '../utils/mutex.dart';
import 'package:audioplayers/audioplayers.dart';

class ChunkTimeline {
  final int chunkNumber;
  final int characterCount;
  final String text;
  String wavPath = '';
  int llmReadyMs = 0;
  int synthesisStartMs = 0;
  int synthesisEndMs = 0;
  int enqueueMs = 0;
  int playbackStartMs = 0;
  int playbackEndMs = 0;

  ChunkTimeline(this.chunkNumber, this.characterCount, [this.text = '']);
}

class StreamingMetrics {
  int? llmFirstTokenMs;
  int? llmFirstChunkReadyMs;
  int? ttsFirstChunkSubmittedMs;
  int? ttsFirstChunkCompleteMs;
  int? playbackStartedMs;
  int? llmGenerationCompleteMs;
  int? totalTtfaMs;

  int forcedTimeoutFlushes = 0;
  int forcedMaxLengthSplits = 0;
  int chunkMergeCount = 0;

  int peakQueueDepth = 0;
  
  int totalChunkLatencyMs = 0;
  int maxChunkLatencyMs = 0;
  int completedChunksCount = 0;

  // New TTS Instrumentation Metrics
  int ttsTimeDuringLlmMs = 0;
  int ttsChunksDuringLlm = 0;
  int ttsTimeAfterLlmMs = 0;
  int ttsChunksAfterLlm = 0;
}

class TtsStreamingSession {
  final String voiceId;
  final double speedFactor;
  final int generationId;
  final SpeechSynthesisService _service;
  
  final Queue<ChunkTimeline> pendingSentences = Queue();
  final StreamingMetrics metrics = StreamingMetrics();
  final Stopwatch pipelineStopwatch;
  
  bool isComplete = false;
  bool isCancelled = false;
  bool isSynthesizing = false;
  bool isLlmGenerating = true;
  
  final Completer<void> _completer = Completer<void>();
  Future<void> get future => _completer.future;

  int _chunkCounter = 0;

  TtsStreamingSession(this._service, {required this.voiceId, this.speedFactor = 1.0, required this.generationId, required this.pipelineStopwatch});

  void addTextChunk(String chunk) {
    if (isCancelled) return;
    final timeline = ChunkTimeline(++_chunkCounter, chunk.length, chunk);
    timeline.llmReadyMs = pipelineStopwatch.elapsedMilliseconds;
    metrics.llmFirstChunkReadyMs ??= timeline.llmReadyMs;
    pendingSentences.add(timeline);
  }

  void complete() {
    isComplete = true;
    metrics.llmGenerationCompleteMs = pipelineStopwatch.elapsedMilliseconds;
  }

  void cancel() {
    isCancelled = true;
    isComplete = true;
    pendingSentences.clear();
    _service.cancelAll();
    _resolve();
  }

  void _resolve() {
    if (!_completer.isCompleted) _completer.complete();
  }
}

final speechSynthesisServiceProvider = Provider<SpeechSynthesisService>((ref) {
  final service = SpeechSynthesisService(
    registry: ref.watch(ttsEngineRegistryProvider),
    audioCache: ref.watch(audioCacheServiceProvider),
    voiceRepository: ref.watch(voiceRepositoryProvider),
    lifecycleService: ref.watch(ttsEngineLifecycleServiceProvider),
    audioPlaybackService: ref.watch(audioPlaybackServiceProvider),
  );
  ref.onDispose(() {
    service.cancelAll();
  });
  return service;
});

class SpeechSynthesisService {
  final TtsEngineRegistry registry;
  final AudioCacheService audioCache;
  final VoiceRepository voiceRepository;
  final TtsEngineLifecycleService lifecycleService;
  final AudioPlaybackService audioPlaybackService;

  final AdaptiveChunker _chunker = const AdaptiveChunker(minCharacters: 100, maxCharacters: 220);
  final Mutex _synthesisMutex = Mutex();
  
  int _generationId = 0;
  final int maxQueuedWavs = 2;
  
  SpeechSynthesisService({
    required this.registry,
    required this.audioCache,
    required this.voiceRepository,
    required this.lifecycleService,
    required this.audioPlaybackService,
  });

  TtsStreamingSession startStreamingSession({
    required String voiceId,
    double speedFactor = 1.0,
  }) {
    _generationId++;
    final int currentGen = _generationId;
    final stopwatch = Stopwatch()..start();
    
    final session = TtsStreamingSession(
      this, 
      voiceId: voiceId, 
      speedFactor: speedFactor, 
      generationId: currentGen,
      pipelineStopwatch: stopwatch,
    );
    
    _runStreamingWorker(session);
    
    return session;
  }

  Future<void> _runStreamingWorker(TtsStreamingSession session) async {
    final Queue<ChunkTimeline> playbackQueue = Queue();
    final List<ChunkTimeline> timelines = [];
    bool isSynthesizing = true;

    int longestChunk = 0;
    int shortestChunk = 999999;
    int totalSynthesisTimeMs = 0;
    int synthesizedChunksCount = 0;
    int playbackIdleTimeMs = 0;
    int synthesisIdleTimeMs = 0;
    int totalQueueDepth = 0;
    int queueChecks = 0;

    StreamSubscription? playerStateSub;
    
    // Playback loop
    Future<void> processPlaybackQueue() async {
      final idleStopwatch = Stopwatch()..start();
      try {
        while (session.generationId == _generationId && !session.isCancelled) {
          queueChecks++;
          totalQueueDepth += playbackQueue.length;
          session.metrics.peakQueueDepth = max(session.metrics.peakQueueDepth, playbackQueue.length);

          if (playbackQueue.isNotEmpty) {
            final timeline = playbackQueue.removeFirst();
            idleStopwatch.stop();
            playbackIdleTimeMs += idleStopwatch.elapsedMilliseconds;
            
            session.metrics.playbackStartedMs ??= session.pipelineStopwatch.elapsedMilliseconds;
            session.metrics.totalTtfaMs ??= session.metrics.playbackStartedMs;
            
            timeline.playbackStartMs = session.pipelineStopwatch.elapsedMilliseconds;
            
            // Calculate latency
            final chunkLatency = timeline.playbackStartMs - timeline.llmReadyMs;
            session.metrics.totalChunkLatencyMs += chunkLatency;
            session.metrics.maxChunkLatencyMs = max(session.metrics.maxChunkLatencyMs, chunkLatency);
            session.metrics.completedChunksCount++;

            try {
              await audioPlaybackService.playLocalFile(timeline.wavPath);

              final completer = Completer<void>();
              playerStateSub?.cancel();
              playerStateSub = audioPlaybackService.onPlayerStateChanged.listen((state) {
                if (state == PlayerState.completed || state == PlayerState.stopped) {
                  if (!completer.isCompleted) completer.complete();
                }
              });
              await completer.future;
            } catch (e, st) {
              VoiceLogger.logError('Error playing chunk ${timeline.chunkNumber} (${timeline.wavPath}): $e', e, st);
            } finally {
              playerStateSub?.cancel();
              timeline.playbackEndMs = session.pipelineStopwatch.elapsedMilliseconds;

              // Delete temporary WAV file after playback
              try {
                final file = File(timeline.wavPath);
                if (await file.exists()) await file.delete();
              } catch (_) {}
            }
            
            idleStopwatch.reset();
            idleStopwatch.start();
          } else if (!isSynthesizing) {
            break; // All done
          } else {
            await Future.delayed(const Duration(milliseconds: 50));
          }
        }
      } catch (e, st) {
        VoiceLogger.logError('Playback processing loop crashed: $e', e, st);
        session.cancel();
      } finally {
        playerStateSub?.cancel();
      }
    }

    final playbackFuture = processPlaybackQueue();

    try {
      try {
        final synthIdleStopwatch = Stopwatch()..start();

        while (session.generationId == _generationId && !session.isCancelled) {
          if (session.pendingSentences.isEmpty) {
             if (session.isComplete) {
                break; // Stream finished and no more sentences
             }
             await Future.delayed(const Duration(milliseconds: 50));
             continue;
          }

          final timeline = session.pendingSentences.removeFirst();
          final chunkText = timeline.text;
          timelines.add(timeline);
          
          longestChunk = max(longestChunk, chunkText.length);
          shortestChunk = min(shortestChunk, chunkText.length);

          // Back-pressure
          while (playbackQueue.length >= maxQueuedWavs) {
            if (session.generationId != _generationId || session.isCancelled) break;
            await Future.delayed(const Duration(milliseconds: 50));
          }

          if (session.generationId != _generationId || session.isCancelled) break;

          synthIdleStopwatch.stop();
          synthesisIdleTimeMs += synthIdleStopwatch.elapsedMilliseconds;

          // Strictly serialize synthesis through the Mutex to protect ANE.
          timeline.synthesisStartMs = session.pipelineStopwatch.elapsedMilliseconds;
          session.metrics.ttsFirstChunkSubmittedMs ??= session.pipelineStopwatch.elapsedMilliseconds;

          final chunkStopwatch = Stopwatch()..start();
          session.isSynthesizing = true;
          final cachePath = await _synthesisMutex.protect(() async {
              // Check generation again once we acquire the lock, in case it was cancelled while waiting
              if (session.generationId != _generationId || session.isCancelled) return null;
              return await _synthesizeSingleChunk(
                  text: chunkText, voiceId: session.voiceId, speedFactor: session.speedFactor);
          });
          session.isSynthesizing = false;
          chunkStopwatch.stop();
          timeline.synthesisEndMs = session.pipelineStopwatch.elapsedMilliseconds;
          session.metrics.ttsFirstChunkCompleteMs ??= session.pipelineStopwatch.elapsedMilliseconds;
          
          if (session.generationId != _generationId || session.isCancelled) {
              // If cancelled during synthesis, discard the newly generated file
              if (cachePath != null) {
                 try {
                    final file = File(cachePath);
                    if (await file.exists()) await file.delete();
                 } catch (_) {}
              }
              break;
          }

          if (cachePath != null) {
              timeline.wavPath = cachePath;
              timeline.enqueueMs = session.pipelineStopwatch.elapsedMilliseconds;
              totalSynthesisTimeMs += chunkStopwatch.elapsedMilliseconds;
              synthesizedChunksCount++;
              
              if (session.isLlmGenerating) {
                 session.metrics.ttsTimeDuringLlmMs += chunkStopwatch.elapsedMilliseconds;
                 session.metrics.ttsChunksDuringLlm++;
              } else {
                 session.metrics.ttsTimeAfterLlmMs += chunkStopwatch.elapsedMilliseconds;
                 session.metrics.ttsChunksAfterLlm++;
              }

              playbackQueue.add(timeline);
          }

          synthIdleStopwatch.reset();
          synthIdleStopwatch.start();
        }
      } finally {
        isSynthesizing = false;
      }
      
      await playbackFuture;
    } catch (e, st) {
      VoiceLogger.logError('Streaming worker failed: $e', e, st);
    } finally {
      session.pipelineStopwatch.stop();
      
      // Cleanup any remaining WAV files in the queue due to cancellation
      while (playbackQueue.isNotEmpty) {
        final timeline = playbackQueue.removeFirst();
        try {
          if (timeline.wavPath.isNotEmpty) {
            final file = File(timeline.wavPath);
            if (await file.exists()) await file.delete();
          }
        } catch (_) {}
      }


    // Log metrics
    if (session.generationId == _generationId) {
       _logPerformanceExtended(
         totalChars: timelines.fold(0, (sum, t) => sum + t.characterCount),
         chunksCount: timelines.length,
         longestChunk: longestChunk,
         shortestChunk: shortestChunk == 999999 ? 0 : shortestChunk,
         avgSynthesisTimePerChunk: synthesizedChunksCount > 0 ? (totalSynthesisTimeMs / synthesizedChunksCount).round() : 0,
         avgQueueDepth: queueChecks > 0 ? (totalQueueDepth / queueChecks) : 0.0,
         playbackIdleTimeMs: playbackIdleTimeMs,
         synthesisIdleTimeMs: synthesisIdleTimeMs,
         timeToFirstAudioMs: session.metrics.totalTtfaMs ?? 0,
         totalPipelineMs: session.pipelineStopwatch.elapsedMilliseconds,
       );
       
       final tlineBuffer = StringBuffer();
       tlineBuffer.writeln('========== STREAMING METRICS ==========');
       tlineBuffer.writeln('LLM First Token           : ${session.metrics.llmFirstTokenMs ?? 0} ms');
       tlineBuffer.writeln('LLM First Chunk Ready     : ${session.metrics.llmFirstChunkReadyMs ?? 0} ms');
       tlineBuffer.writeln('TTS First Chunk Submitted : ${session.metrics.ttsFirstChunkSubmittedMs ?? 0} ms');
       tlineBuffer.writeln('TTS First Chunk Complete  : ${session.metrics.ttsFirstChunkCompleteMs ?? 0} ms');
       tlineBuffer.writeln('Playback Started          : ${session.metrics.playbackStartedMs ?? 0} ms');
       tlineBuffer.writeln('LLM Generation Complete   : ${session.metrics.llmGenerationCompleteMs ?? 0} ms');
       tlineBuffer.writeln('Total TTFA                : ${session.metrics.totalTtfaMs ?? 0} ms');
       
       final int completed = session.metrics.completedChunksCount;
       tlineBuffer.writeln('Average Chunk Latency     : ${completed > 0 ? (session.metrics.totalChunkLatencyMs / completed).round() : 0} ms');
       tlineBuffer.writeln('Maximum Chunk Latency     : ${session.metrics.maxChunkLatencyMs} ms');
       
       tlineBuffer.writeln('Forced Timeout Flushes    : ${session.metrics.forcedTimeoutFlushes}');
       tlineBuffer.writeln('Forced Max-Length Splits  : ${session.metrics.forcedMaxLengthSplits}');
       tlineBuffer.writeln('Chunk Merge Count         : ${session.metrics.chunkMergeCount}');
       tlineBuffer.writeln('Peak Queue Depth          : ${session.metrics.peakQueueDepth}');
       tlineBuffer.writeln('======================================');

       tlineBuffer.writeln('========== POCKETTTS THROUGHPUT ==========');
       final int avgSynthDuringLlm = session.metrics.ttsChunksDuringLlm > 0 
           ? (session.metrics.ttsTimeDuringLlmMs / session.metrics.ttsChunksDuringLlm).round() 
           : 0;
       final int avgSynthAfterLlm = session.metrics.ttsChunksAfterLlm > 0 
           ? (session.metrics.ttsTimeAfterLlmMs / session.metrics.ttsChunksAfterLlm).round() 
           : 0;
       tlineBuffer.writeln('Average synthesis while LLM active : $avgSynthDuringLlm ms');
       tlineBuffer.writeln('Average synthesis while LLM idle   : $avgSynthAfterLlm ms');
       tlineBuffer.writeln('==========================================');
       
       tlineBuffer.writeln('========== PROGRESSIVE TIMELINE ==========');
       for (final t in timelines) {
         if (t.synthesisEndMs > 0) {
            tlineBuffer.writeln('Chunk ${t.chunkNumber} (${t.characterCount} chars)');
            tlineBuffer.writeln('Synthesize: ${t.synthesisStartMs / 1000}s -> ${t.synthesisEndMs / 1000}s');
            if (t.playbackEndMs > 0) {
               tlineBuffer.writeln('Playback:   ${t.playbackStartMs / 1000}s -> ${t.playbackEndMs / 1000}s');
            } else {
               tlineBuffer.writeln('Playback:   (cancelled)');
            }
            tlineBuffer.writeln('');
         }
       }
       tlineBuffer.writeln('==========================================');
       VoiceLogger.logEvent('Session Completed\n${tlineBuffer.toString()}');
    }

      session._resolve();
    }
  }

  /// Progressively synthesizes and plays the text (backward compatibility).
  Future<void> playProgressive({
    required String text,
    required String voiceId,
    double speedFactor = 1.0,
  }) async {
     final session = startStreamingSession(voiceId: voiceId, speedFactor: speedFactor);
     final chunks = _chunker.chunkText(text);
     for (final chunk in chunks) {
        session.addTextChunk(chunk);
     }
     session.complete();
     await session.future;
  }

  Future<String> _synthesizeSingleChunk({
    required String text,
    required String voiceId,
    required double speedFactor,
  }) async {
    final voice = await voiceRepository.getVoiceById(voiceId) ??
        VoiceProfile(
          id: voiceId,
          name: 'AIDeen Natural Voice',
          referenceTranscript: '',
          preferredEngineId: 'pocket_tts_coreml',
          engineVersion: '1.0',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

    final engineId = voice.preferredEngineId;
    final engine = registry.findEngine(engineId) ?? registry.defaultEngine;

    final cachePath = await audioCache.getCachedAudioPath(
      text, 
      voiceId, 
      speedFactor, 
      voice.engineVersion,
    );
    
    if (cachePath != null) return cachePath;

    await lifecycleService.ensureEngineReady();

    final Uint8List wavBytes;
    if (engine is PocketTtsCoremlRunner) {
      wavBytes = await engine.synthesizeWithVoiceId(
        text: text,
        voiceId: voiceId,
        speedFactor: speedFactor,
      );
    } else {
      throw Exception('Unsupported TTS engine: \${engine.runtimeType}');
    }

    return await audioCache.cacheAudio(
      text, 
      voiceId, 
      speedFactor, 
      voice.engineVersion, 
      wavBytes,
    );
  }

  void cancelAll() {
    _generationId++;
    audioPlaybackService.stop();
    VoiceLogger.logEvent('All synthesis jobs and playback cancelled.');
  }

  void _logPerformanceExtended({
    required int totalChars,
    required int chunksCount,
    required int longestChunk,
    required int shortestChunk,
    required int avgSynthesisTimePerChunk,
    required double avgQueueDepth,
    required int playbackIdleTimeMs,
    required int synthesisIdleTimeMs,
    required int timeToFirstAudioMs,
    required int totalPipelineMs,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('========== TTS PIPELINE PERFORMANCE ==========');
    buffer.writeln('Total Characters: $totalChars');
    buffer.writeln('Total Chunks: $chunksCount');
    buffer.writeln('Longest Chunk: $longestChunk chars');
    buffer.writeln('Shortest Chunk: $shortestChunk chars');
    buffer.writeln('Average Synthesis Time/Chunk: $avgSynthesisTimePerChunk ms');
    buffer.writeln('Average Queue Depth: ${avgQueueDepth.toStringAsFixed(2)}');
    buffer.writeln('Playback Idle Time: $playbackIdleTimeMs ms');
    buffer.writeln('Synthesis Idle Time (Back-pressure): $synthesisIdleTimeMs ms');
    buffer.writeln('Time to First Audio: $timeToFirstAudioMs ms');
    buffer.writeln('Total Playback Duration: $totalPipelineMs ms');
    buffer.writeln('==============================================');
    
    VoiceLogger.logEvent('TTS Run Completed\n${buffer.toString()}');
  }


}
