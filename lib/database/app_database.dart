import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables/characters_table.dart';
import 'tables/chats_table.dart';
import 'tables/messages_table.dart';
import 'tables/history_summaries_table.dart';
import 'tables/memories_table.dart';
import 'tables/lore_books_table.dart';
import 'tables/lore_entries_table.dart';
import 'tables/model_configs_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/story_knowledge_table.dart';
import 'tables/chat_detected_entities_table.dart';
import 'tables/voice_library_table.dart';
import 'tables/tts_audio_cache_table.dart';
import 'tables/assistant_profile_table.dart';
import 'tables/privacy_settings_table.dart';
import 'tables/surah_table.dart';
import 'tables/ayah_table.dart';
import 'tables/tafsir_table.dart';
import 'tables/hadith_collection_table.dart';
import 'tables/hadith_book_table.dart';
import 'tables/hadith_table.dart';
import '../features/qdi/data/services/islamic_knowledge_seeder.dart';


part 'app_database.g.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

@DriftDatabase(tables: [
  CharactersTable,
  ChatsTable,
  MessagesTable,
  HistorySummariesTable,
  MemoriesTable,
  LoreBooksTable,
  LoreEntriesTable,
  ModelConfigsTable,
  AppSettingsTable,
  StoryKnowledgeTable,
  ChatDetectedEntitiesTable,
  VoiceLibraryTable,
  TtsAudioCacheTable,
  AssistantProfileTable,
  PrivacySettingsTable,
  SurahTable,
  AyahTable,
  TafsirTable,
  HadithCollectionTable,
  HadithBookTable,
  HadithTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(chatsTable, chatsTable.userName);
          }
          if (from < 3) {
            await m.addColumn(modelConfigsTable, modelConfigsTable.promptFormatOverride);
          }
          if (from < 4) {
            await m.addColumn(loreEntriesTable, loreEntriesTable.isConstant);
          }
          if (from < 5) {
            await m.addColumn(modelConfigsTable, modelConfigsTable.customPromptTemplate);
          }
          if (from < 6) {
            await m.createTable(storyKnowledgeTable);
          }
          if (from < 7) {
            final columns = await customSelect('PRAGMA table_info(messages_table)').get();
            final hasColumn = columns.any((c) => c.read<String>('name') == 'story_knowledge_processed');
            if (!hasColumn) {
              await m.addColumn(messagesTable, messagesTable.storyKnowledgeProcessed);
            }
          }
          if (from < 8) {
            // Create indexes explicitly for existing databases
            await customStatement('CREATE INDEX IF NOT EXISTS idx_messages_chat_id_processed ON messages_table (chat_id, story_knowledge_processed);');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_story_knowledge_chat_id ON story_knowledge_table (chat_id);');
          }
          if (from < 9) {
            final columns = await customSelect('PRAGMA table_info(characters_table)').get();
            final hasEnableOnlineImages = columns.any((c) => c.read<String>('name') == 'enable_online_images');
            if (!hasEnableOnlineImages) {
              await m.addColumn(charactersTable, charactersTable.enableOnlineImages);
            }
            final hasUniverse = columns.any((c) => c.read<String>('name') == 'universe');
            if (!hasUniverse) {
              await m.addColumn(charactersTable, charactersTable.universe);
            }
          }
          if (from < 10) {
            await m.createTable(chatDetectedEntitiesTable);
            await customStatement('CREATE INDEX IF NOT EXISTS idx_chat_detected_entities_chat_id ON chat_detected_entities_table (chat_id);');
          }
          if (from < 11) {
            final characterCols = await customSelect('PRAGMA table_info(characters_table)').get();
            if (!characterCols.any((c) => c.read<String>('name') == 'media_type')) {
              await m.addColumn(charactersTable, charactersTable.mediaType);
            }
            if (!characterCols.any((c) => c.read<String>('name') == 'fandom_wiki')) {
              await m.addColumn(charactersTable, charactersTable.fandomWiki);
            }
            
            // Note: If chatDetectedEntitiesTable was created in step 10, it already has these columns.
            final entityCols = await customSelect('PRAGMA table_info(chat_detected_entities_table)').get();
            if (!entityCols.any((c) => c.read<String>('name') == 'media_type')) {
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.mediaType);
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.fandomWiki);
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.detectedName);
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.resolvedPageTitle);
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.imageProvider);
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.imageUrl);
              await m.addColumn(chatDetectedEntitiesTable, chatDetectedEntitiesTable.failureReason);
            }
          }
          if (from < 12) {
            await m.createTable(voiceLibraryTable);
            
            final characterCols = await customSelect('PRAGMA table_info(characters_table)').get();
            if (!characterCols.any((c) => c.read<String>('name') == 'voice_id')) {
              await m.addColumn(charactersTable, charactersTable.voiceId);
            }
            if (!characterCols.any((c) => c.read<String>('name') == 'voice_playback_settings_json')) {
              await m.addColumn(charactersTable, charactersTable.voicePlaybackSettingsJson);
            }
            
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_voice_library_name '
              'ON voice_library_table (name);'
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_voice_library_language '
              'ON voice_library_table (language);'
            );
          }
          if (from < 13) {
            await m.createTable(ttsAudioCacheTable);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tts_audio_cache_accessed '
              'ON tts_audio_cache_table (last_accessed_at);'
            );
          }
          if (from < 14) {
            // Migrate any voice packs that were saved with the old f5_tts engine ID
            // to the correct chatterbox_onnx engine ID.
            await customStatement(
              "UPDATE voice_library_table "
              "SET preferred_engine_id = 'chatterbox_onnx', "
              "    preferred_engine_version = 'q4' "
              "WHERE preferred_engine_id = 'f5_tts' "
              "   OR preferred_engine_id = 'base';"
            );
          }
          if (from < 15) {
            // Recreate voice_library_table to properly apply nullable columns
            // (e.g. embedding_path, preview_audio_path) to existing SQLite schemas
            await m.alterTable(TableMigration(voiceLibraryTable));
            
            // Also ensure story_knowledge_table category column exists if skipped
            final columns = await customSelect('PRAGMA table_info(story_knowledge_table)').get();
            final hasCategory = columns.any((c) => c.read<String>('name') == 'category');
            if (!hasCategory) {
              await m.addColumn(storyKnowledgeTable, storyKnowledgeTable.category);
            }
          }
          if (from < 16) {
            await m.addColumn(charactersTable, charactersTable.postHistoryInstructions);
            await m.addColumn(charactersTable, charactersTable.depthPrompt);
            await m.addColumn(charactersTable, charactersTable.depthPromptDepth);
          }
          if (from < 17) {
            await m.createTable(assistantProfileTable);
            await m.createTable(privacySettingsTable);
          }
          if (from < 18) {
            await m.createTable(surahTable);
            await m.createTable(ayahTable);
            await m.createTable(tafsirTable);
            await m.createTable(hadithCollectionTable);
            await m.createTable(hadithBookTable);
            await m.createTable(hadithTable);
          }
        },
        beforeOpen: (details) async {
          // Enable foreign keys
          await customStatement('PRAGMA foreign_keys = ON');

          try {
            await customStatement('''
              CREATE TABLE IF NOT EXISTS citations_table (
                id TEXT PRIMARY KEY,
                chat_id TEXT NOT NULL,
                message_id TEXT NOT NULL,
                source_id TEXT NOT NULL,
                source_origin TEXT NOT NULL DEFAULT 'local',
                title TEXT NOT NULL,
                subtitle TEXT,
                claimed_text TEXT,
                actual_text TEXT,
                status TEXT NOT NULL DEFAULT 'verified',
                failure_reason TEXT,
                created_at INTEGER NOT NULL
              );
            ''');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_citations_chat_id ON citations_table (chat_id);');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_citations_message_id ON citations_table (message_id);');

            await customStatement('''
              INSERT OR IGNORE INTO characters_table (
                id, name, description, personality, scenario, greetings_json,
                example_messages, creator_notes, system_prompt, tags_json,
                enable_online_images, universe, media_type, created_at, updated_at
              ) VALUES (
                'aideen_default', 'AIDeen', 'Islamic AI Assistant',
                'Knowledgeable, humble, respectful Islamic assistant', 'Islamic knowledge consultation',
                '["As-salamu alaykum. How may I assist you with Quran, Hadith, or Islamic jurisprudence today?"]',
                '', '', '', '["Islamic","Quran","Hadith","Fiqh"]',
                0, '', 'Other', strftime('%s', 'now'), strftime('%s', 'now')
              );
            ''');

            await customStatement('''
              INSERT OR IGNORE INTO assistant_profile_table (
                id, display_name, default_madhhab, perspective_mode,
                citation_style, confidence_mode, response_style, language_preference,
                tts_enabled, created_at, updated_at
              ) VALUES (
                'aideen_default', 'AIDeen', 'general', 'general',
                'inline_ids', 'when_low', 'detailed', 'en',
                0, strftime('%s', 'now'), strftime('%s', 'now')
              );
            ''');

            // Automatically seed canonical Quran & Hadith packs if database is empty
            await IslamicKnowledgeSeeder(this).seedIfEmpty();
          } catch (_) {}
        },
      );
}

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final newFile = File(p.join(dbFolder.path, 'aideen.sqlite'));
    final oldFile = File(p.join(dbFolder.path, 'private_tavern.sqlite'));
    if (!await newFile.exists() && await oldFile.exists()) {
      await oldFile.rename(newFile.path);
    }
    return NativeDatabase.createInBackground(newFile);
  });
}
