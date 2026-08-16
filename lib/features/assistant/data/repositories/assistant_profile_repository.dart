import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/islamic_assistant_profile.dart';
import '../../../voice/domain/entities/voice_playback_settings.dart';

final assistantProfileRepositoryProvider = Provider<AssistantProfileRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AssistantProfileRepository(db);
});

final activeAssistantProfileProvider = StreamProvider<IslamicAssistantProfile>((ref) {
  final repo = ref.watch(assistantProfileRepositoryProvider);
  return repo.watchProfile();
});

class AssistantProfileRepository {
  final AppDatabase _db;
  static const _defaultProfileId = 'aideen_default';

  AssistantProfileRepository(this._db);

  IslamicAssistantProfile _mapToEntity(AssistantProfileTableData data) {
    VoicePlaybackSettings? voiceSettings;
    if (data.voicePlaybackSettingsJson != null && data.voicePlaybackSettingsJson!.isNotEmpty) {
      try {
        voiceSettings = VoicePlaybackSettings.fromJson(jsonDecode(data.voicePlaybackSettingsJson!));
      } catch (_) {}
    }

    return IslamicAssistantProfile(
      id: data.id,
      displayName: data.displayName,
      customSystemPrompt: data.customSystemPrompt,
      defaultMadhhab: data.defaultMadhhab,
      perspectiveMode: data.perspectiveMode,
      citationStyle: data.citationStyle,
      confidenceMode: data.confidenceMode,
      responseStyle: data.responseStyle,
      languagePreference: data.languagePreference,
      ttsEnabled: data.ttsEnabled,
      voiceId: data.voiceId,
      voiceSettings: voiceSettings,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }

  AssistantProfileTableCompanion _mapToCompanion(IslamicAssistantProfile entity) {
    return AssistantProfileTableCompanion.insert(
      id: entity.id,
      displayName: entity.displayName,
      customSystemPrompt: Value(entity.customSystemPrompt),
      defaultMadhhab: Value(entity.defaultMadhhab),
      perspectiveMode: Value(entity.perspectiveMode),
      citationStyle: Value(entity.citationStyle),
      confidenceMode: Value(entity.confidenceMode),
      responseStyle: Value(entity.responseStyle),
      languagePreference: Value(entity.languagePreference),
      ttsEnabled: Value(entity.ttsEnabled),
      voiceId: Value(entity.voiceId),
      voicePlaybackSettingsJson: Value(entity.voiceSettings != null ? jsonEncode(entity.voiceSettings!.toJson()) : null),
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  Future<void> _ensureCharacterRowExists(String displayName, {String? customPrompt}) async {
    try {
      await _db.into(_db.charactersTable).insertOnConflictUpdate(
        CharactersTableCompanion.insert(
          id: _defaultProfileId,
          name: displayName,
          description: 'Islamic AI Assistant',
          personality: 'Knowledgeable, humble, respectful Islamic assistant',
          scenario: 'Islamic knowledge consultation',
          greetingsJson: '["As-salamu alaykum. How may I assist you with Quran, Hadith, or Islamic jurisprudence today?"]',
          exampleMessages: '',
          creatorNotes: '',
          systemPrompt: customPrompt ?? '',
          tagsJson: '["Islamic","Quran","Hadith","Fiqh"]',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    } catch (_) {}
  }

  Future<IslamicAssistantProfile> getProfile() async {
    final query = _db.select(_db.assistantProfileTable)..where((t) => t.id.equals(_defaultProfileId));
    final result = await query.getSingleOrNull();

    if (result != null) {
      final profile = _mapToEntity(result);
      await _ensureCharacterRowExists(profile.displayName, customPrompt: profile.customSystemPrompt);
      return profile;
    }

    // Create default profile if not exists
    final defaultProfile = IslamicAssistantProfile(
      id: _defaultProfileId,
      displayName: 'AIDeen',
      defaultMadhhab: 'general',
      perspectiveMode: 'general',
      citationStyle: 'inline_ids',
      confidenceMode: 'when_low',
      responseStyle: 'detailed',
      languagePreference: 'en',
      ttsEnabled: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _ensureCharacterRowExists(defaultProfile.displayName);
    await _db.into(_db.assistantProfileTable).insertOnConflictUpdate(_mapToCompanion(defaultProfile));
    return defaultProfile;
  }

  Stream<IslamicAssistantProfile> watchProfile() {
    return (_db.select(_db.assistantProfileTable)..where((t) => t.id.equals(_defaultProfileId)))
        .watchSingleOrNull()
        .asyncMap((result) async {
          if (result != null) {
            final profile = _mapToEntity(result);
            await _ensureCharacterRowExists(profile.displayName, customPrompt: profile.customSystemPrompt);
            return profile;
          }
          return await getProfile();
        });
  }

  Future<void> updateProfile(IslamicAssistantProfile updated) async {
    await _ensureCharacterRowExists(updated.displayName, customPrompt: updated.customSystemPrompt);
    await _db.into(_db.assistantProfileTable).insertOnConflictUpdate(_mapToCompanion(updated));
  }
}
