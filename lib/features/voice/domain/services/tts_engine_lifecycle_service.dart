import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../infrastructure/tts/tts_engine_registry.dart';
import '../../infrastructure/tts/tts_engine.dart';
import '../../utils/voice_logger.dart';

final ttsEngineLifecycleServiceProvider = Provider<TtsEngineLifecycleService>((ref) {
  final service = TtsEngineLifecycleService(
    registry: ref.watch(ttsEngineRegistryProvider),
  );
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

class TtsEngineLifecycleService {
  final TtsEngineRegistry registry;

  int _activeChatCount = 0;
  Timer? _idleTimer;
  AppLifecycleListener? _lifecycleListener;
  late final _MemoryObserver _memoryObserver;

  // Configurable idle timeout
  static const Duration _idleTimeout = Duration(minutes: 5);

  TtsEngineLifecycleService({
    required this.registry,
  }) {
    _initLifecycleListener();
  }

  void _initLifecycleListener() {
    _lifecycleListener = AppLifecycleListener(
      onStateChange: _handleAppStateChange,
    );
    _memoryObserver = _MemoryObserver(_handleMemoryPressure);
    WidgetsBinding.instance.addObserver(_memoryObserver);
  }

  void _handleAppStateChange(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      VoiceLogger.logEvent('App backgrounded. Forcing TTS engine unload.');
      _unloadEngine();
    }
  }

  void _handleMemoryPressure() {
    VoiceLogger.logEvent('iOS Memory Pressure Warning received. Forcing TTS engine unload.');
    _unloadEngine();
  }

  /// Called when a user enters a chat that has a voice assigned.
  Future<void> notifyChatOpened(String voiceId) async {
    _activeChatCount++;
    VoiceLogger.logEvent('Chat opened (active: $_activeChatCount). Preloading TTS engine for voice $voiceId.');
    
    // Clear any pending idle unload
    _idleTimer?.cancel();

    try {
      await _preloadEngine();
    } catch (e) {
      VoiceLogger.logError('Failed to preload TTS engine', e);
    }
  }

  /// Called when a user leaves a chat.
  void notifyChatClosed() {
    if (_activeChatCount > 0) {
      _activeChatCount--;
    }
    
    VoiceLogger.logEvent('Chat closed (active: $_activeChatCount).');
    
    if (_activeChatCount == 0) {
      _resetIdleTimer();
    }
  }

  /// Resets the idle timer. Should be called whenever synthesis occurs.
  void recordActivity() {
    if (_activeChatCount == 0) {
      _resetIdleTimer();
    } else {
      _idleTimer?.cancel(); // Cancel timer while active in chat
    }
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(_idleTimeout, () {
      VoiceLogger.logEvent('TTS Engine idle timeout reached. Unloading.');
      _unloadEngine();
    });
  }

  Future<void> _preloadEngine() async {
    final engine = registry.defaultEngine;
    
    if (engine.isReady) {
      VoiceLogger.logEvent('TTS Engine already loaded.');
      return;
    }

    
    await for (final progress in engine.load()) {
      if (progress.phase == TtsLoadPhase.error) {
        throw Exception(progress.errorMessage ?? 'Unknown load error');
      }
    }
  }

  Future<void> _unloadEngine() async {
    _idleTimer?.cancel();
    final engine = registry.defaultEngine;
    if (engine.isReady) {
      await engine.unload();
    }
  }
  
  /// Called just before synthesis to ensure the engine is ready.
  Future<void> ensureEngineReady() async {
    recordActivity();
    await _preloadEngine();
  }

  void dispose() {
    _lifecycleListener?.dispose();
    WidgetsBinding.instance.removeObserver(_memoryObserver);
    _idleTimer?.cancel();
    _unloadEngine();
  }
}

class _MemoryObserver extends WidgetsBindingObserver {
  final VoidCallback onMemoryPressure;
  _MemoryObserver(this.onMemoryPressure);
  
  @override
  void didHaveMemoryPressure() {
    onMemoryPressure();
  }
}
