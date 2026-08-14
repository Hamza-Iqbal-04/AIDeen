import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/providers/voice_providers.dart';
import 'speech_synthesis_service.dart';
import '../../../../features/settings/presentation/providers/chat_defaults_provider.dart';
import '../../../../features/characters/presentation/providers/character_providers.dart';

final chatVoiceServiceProvider = Provider<ChatVoiceService>((ref) {
  return ChatVoiceService(
    ref.read(speechSynthesisServiceProvider),
    ref,
  );
});

class ChatVoiceService {
  final SpeechSynthesisService _synthesisService;
  final Ref _ref;

  ChatVoiceService(this._synthesisService, this._ref);

  /// Progressively synthesizes and plays the text (backward compatibility).
  Future<void> playProgressive({
    required String text,
    required String voiceId,
    String? characterId,
    double speedFactor = 1.0,
  }) async {
    bool skipRoleplayNarration = _ref.read(chatDefaultsProvider).skipRoleplayNarration;
    
    if (characterId != null) {
      try {
        final repo = _ref.read(characterRepositoryProvider);
        final character = await repo.getCharacterById(characterId);
        if (character != null && character.voicePlaybackSettings?.skipRoleplayNarration != null) {
          skipRoleplayNarration = character.voicePlaybackSettings!.skipRoleplayNarration!;
        }
      } catch (_) {
        // Fallback to global default
      }
    }
    
    if (skipRoleplayNarration) {
      text = text.replaceAll(RegExp(r'\*[^*]*\*'), ' ');
      text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    
    if (text.isEmpty) return;

    await _synthesisService.playProgressive(
      text: text,
      voiceId: voiceId,
      speedFactor: speedFactor,
    );
  }

  /// Starts a streaming progressive TTS session.
  TtsStreamingSession startStreamingSession({
    required String voiceId,
    double speedFactor = 1.0,
  }) {
    return _synthesisService.startStreamingSession(
      voiceId: voiceId,
      speedFactor: speedFactor,
    );
  }

  /// Cancels any currently active synthesis jobs and stops playback.
  void cancelSynthesis() {
    _synthesisService.cancelAll();
  }
}
