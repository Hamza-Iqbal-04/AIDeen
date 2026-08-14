import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:private_tavern/features/voice/domain/entities/voice_playback_settings.dart';

part 'character.freezed.dart';
part 'character.g.dart';

@freezed
class Character with _$Character {
  const factory Character({
    required String id,
    required String name,
    required String description,
    required String personality,
    required String scenario,
    required List<String> greetings,
    required String exampleMessages,
    required String creatorNotes,
    required String systemPrompt,
    required List<String> tags,
    @JsonKey(includeFromJson: false, includeToJson: false) Uint8List? avatarBytes,
    @Default(false) bool enableOnlineImages,
    @Default('') String universe,
    @Default('Other') String mediaType,
    String? fandomWiki,
    String? voiceId,
    VoicePlaybackSettings? voicePlaybackSettings,
    String? postHistoryInstructions,
    String? depthPrompt,
    @Default(0) int depthPromptDepth,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Character;

  factory Character.fromJson(Map<String, dynamic> json) => _$CharacterFromJson(json);
}
