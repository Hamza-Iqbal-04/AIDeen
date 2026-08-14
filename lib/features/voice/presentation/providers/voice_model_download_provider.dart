import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/voice_model_info.dart';
import '../../infrastructure/model_downloader/model_downloader.dart';
import 'voice_providers.dart';

final voiceModelStatusProvider = AsyncNotifierProvider<VoiceModelStatusNotifier, List<VoiceModelInfo>>(
  VoiceModelStatusNotifier.new,
);

class VoiceModelStatusNotifier extends AsyncNotifier<List<VoiceModelInfo>> {
  @override
  Future<List<VoiceModelInfo>> build() async {
    final repo = ref.watch(voiceModelRepositoryProvider);
    return await repo.getAllModels();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(voiceModelRepositoryProvider);
      final models = await repo.getAllModels();
      state = AsyncValue.data(models);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

class VoiceModelDownloadNotifier extends StateNotifier<Map<String, DownloadProgress>> {
  final Ref ref;
  final Map<String, StreamSubscription> _subscriptions = {};

  VoiceModelDownloadNotifier(this.ref) : super({});

  void startDownload(String modelId) {
    if (_subscriptions.containsKey(modelId)) return; // Already downloading

    final repo = ref.read(voiceModelRepositoryProvider);
    final stream = repo.downloadModel(modelId);
    
    final sub = stream.listen(
      (progress) {
        state = {
          ...state,
          modelId: progress,
        };
        
        if (progress.phase == DownloadPhase.done || progress.phase == DownloadPhase.error) {
          _subscriptions.remove(modelId)?.cancel();
          if (progress.phase == DownloadPhase.done) {
             ref.read(voiceModelStatusProvider.notifier).refresh();
          }
        }
      },
      onError: (err) {
        state = {
          ...state,
          modelId: DownloadProgress(
            modelId: modelId,
            bytesDownloaded: 0,
            totalBytes: 1,
            phase: DownloadPhase.error,
            errorMessage: err.toString(),
          ),
        };
        _subscriptions.remove(modelId)?.cancel();
      },
      cancelOnError: true,
    );
    
    _subscriptions[modelId] = sub;
  }
  
  void cancelDownload(String modelId) {
    _subscriptions.remove(modelId)?.cancel();
    clearProgress(modelId);
  }

  void clearProgress(String modelId) {
    final newState = Map<String, DownloadProgress>.from(state);
    newState.remove(modelId);
    state = newState;
  }
  
  @override
  void dispose() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    super.dispose();
  }
}

final voiceModelDownloadProvider = StateNotifierProvider<VoiceModelDownloadNotifier, Map<String, DownloadProgress>>((ref) {
  return VoiceModelDownloadNotifier(ref);
});
