import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../database/app_database.dart';
import '../../domain/entities/story_knowledge.dart';
import '../../domain/repositories/story_knowledge_repository.dart';
import '../datasources/story_knowledge_local_datasource.dart';

class StoryKnowledgeRepositoryImpl implements StoryKnowledgeRepository {
  final StoryKnowledgeLocalDatasource _datasource;

  StoryKnowledgeRepositoryImpl(this._datasource);

  @override
  Future<List<StoryKnowledge>> getEntries(String chatId) async {
    final rows = await _datasource.getEntriesForChat(chatId);
    return rows.map(_mapToEntity).toList();
  }

  @override
  Future<List<StoryKnowledge>> getEntriesByCategory(String chatId, String category) async {
    final rows = await _datasource.getEntriesByCategory(chatId, category);
    return rows.map(_mapToEntity).toList();
  }

  @override
  bool canAIModify(StoryKnowledge entry) => entry.canAIModify;

  @override
  Future<void> saveEntry(StoryKnowledge entry, {bool isAI = false}) async {
    if (isAI && entry.id.isNotEmpty) {
      final existing = await _datasource.getEntryById(entry.id);
      if (existing != null && !canAIModify(_mapToEntity(existing))) {
        return;
      }
    }
    final validEntry = entry.id.isNotEmpty ? entry : entry.copyWith(id: const Uuid().v4());
    await _datasource.upsertEntry(_mapToCompanion(validEntry));
  }

  @override
  Future<void> deleteEntry(String id, {bool isAI = false}) async {
    final entry = await _datasource.getEntryById(id);
    if (entry != null) {
      final entity = _mapToEntity(entry);
      if (isAI) {
        if (canAIModify(entity)) {
          await _datasource.deleteEntry(id);
        }
      } else {
        await _datasource.deleteEntry(id);
      }
    }
  }

  @override
  Future<String> upsertAIEntries(String chatId, List<StoryKnowledge> entries, int chunkIndex) async {
    final now = DateTime.now();
    final existingCharacters = await getEntriesByCategory(chatId, 'character');

    StringBuffer audit = StringBuffer();
    int mergedCount = 0;
    int insertedCount = 0;
    int verifiedCount = 0;
    int failedCount = 0;

    for (final entry in entries) {
      audit.writeln('Stage 3\nProcessing Entry\nTitle: ${entry.title}');
      StoryKnowledge? existing;

      if (entry.category == 'character') {
        final fastMatch = existingCharacters.where((e) => e.title.toLowerCase() == entry.title.toLowerCase()).toList();
        if (fastMatch.isNotEmpty) {
          existing = fastMatch.first;
        } else {
          final matches = _resolveCharacter(entry, existingCharacters);
          if (matches.length == 1) {
            existing = matches.first;
          } else if (matches.length > 1) {
            existing = null;
          }
        }
      } else {
        final rawExisting = await _datasource.getEntryByTitle(chatId, entry.category, entry.title);
        if (rawExisting != null) {
          existing = _mapToEntity(rawExisting);
        }
      }

      final isMerge = existing != null;
      audit.writeln('Operation: ${isMerge ? 'Merge' : 'Insert'}\nExisting Row: ${isMerge ? 'Yes' : 'No'}\n');

      if (isMerge) {
        if (!canAIModify(existing!)) {
          audit.writeln('Skipped (Cannot Modify)');
          audit.writeln('--------------------------------\n');
          continue;
        }
      }

      audit.writeln('Stage 4\nSQLite Operation\n${isMerge ? 'UPDATE' : 'INSERT'}');

      try {
        String targetId = '';
        if (isMerge) {
          final mergedKeywords = <String>{
            ...existing!.keywords.map((k) => k.toLowerCase()),
            ...entry.keywords.map((k) => k.toLowerCase()),
            if (entry.category == 'character') entry.title.toLowerCase(),
          }.map((k) {
            final oldMatch = existing!.keywords.where((ok) => ok.toLowerCase() == k).firstOrNull;
            if (oldMatch != null) return oldMatch;
            final newMatch = entry.keywords.where((nk) => nk.toLowerCase() == k).firstOrNull;
            if (newMatch != null) return newMatch;
            if (k == entry.title.toLowerCase()) return entry.title;
            return k;
          }).toList();

          final mergedContent = _mergeContent(existing!.content, entry.content);

          final updatedCompanion = StoryKnowledgeTableCompanion(
            id: Value(existing!.id),
            chatId: Value(chatId),
            category: Value(existing!.category),
            title: Value(existing!.title),
            content: Value(mergedContent),
            keywordsJson: Value(jsonEncode(mergedKeywords)),
            importance: Value(entry.importance.toValue()),
            pinned: const Value(false),
            source: const Value('ai'),
            confidence: Value(entry.confidence),
            lastChunkIndex: Value(chunkIndex),
            createdAt: Value(existing!.createdAt),
            updatedAt: Value(now),
          );
          
          targetId = existing!.id;
          await _datasource.upsertEntry(updatedCompanion);

          if (entry.category == 'character') {
            final updatedExisting = existing!.copyWith(
              content: mergedContent,
              keywords: mergedKeywords,
              importance: entry.importance,
              updatedAt: now,
            );
            final eIndex = existingCharacters.indexOf(existing!);
            if (eIndex != -1) {
              existingCharacters[eIndex] = updatedExisting;
            }
          }
        } else {
          final newId = entry.id.isNotEmpty ? entry.id : const Uuid().v4();
          final newCompanion = StoryKnowledgeTableCompanion(
            id: Value(newId),
            chatId: Value(chatId),
            category: Value(entry.category),
            title: Value(entry.title),
            content: Value(entry.content),
            keywordsJson: Value(jsonEncode(entry.keywords)),
            importance: Value(entry.importance.toValue()),
            pinned: const Value(false),
            source: const Value('ai'),
            confidence: Value(entry.confidence), // Preserving generated confidence!
            lastChunkIndex: Value(chunkIndex),
            createdAt: Value(now),
            updatedAt: Value(now),
          );
          
          targetId = newId;
          await _datasource.upsertEntry(newCompanion);

          if (entry.category == 'character') {
            existingCharacters.add(entry.copyWith(id: newId, createdAt: now, updatedAt: now));
          }
        }
        
        audit.writeln('✓ Success\n');

        audit.writeln('Stage 5\nRead-back Verification');
        final allEntries = await getEntries(chatId);
        final verifyEntry = allEntries.where((e) => e.id == targetId).firstOrNull;

        if (verifyEntry != null) {
          audit.writeln('✓ Success\n\nStored Title:\n${verifyEntry.title}\n\nStored Content:\n${verifyEntry.content}\n');
          verifiedCount++;
        } else {
          audit.writeln('✗ Failed\nReason: Row not found after save.\n');
          failedCount++;
        }

        if (isMerge) mergedCount++;
        else insertedCount++;
      } catch (e, stack) {
        failedCount++;
        audit.writeln('✗ Failed\n\nCurrent stage\nStage 4 (SQLite Operation)\nException type\n${e.runtimeType}\nException message\n$e\nStack trace\n$stack\nEntry ID\n${isMerge ? existing!.id : "(New)"}\nChat ID\n$chatId\nEntity title\n${entry.title}\nInsert or Merge\n${isMerge ? "Merge" : "Insert"}\nExisting row (if found)\n${isMerge ? "Yes" : "No"}\nSerialized payload\nTitle: ${entry.title}\nContent: ${entry.content}\nCategory: ${entry.category}\nConfidence: ${entry.confidence}');
        throw Exception(audit.toString());
      }
      audit.writeln('--------------------------------\n');
    }

    audit.writeln('DATABASE SUMMARY\n\nEntries Attempted: ${entries.length}\nMerged: $mergedCount\nInserted: $insertedCount\nVerified: $verifiedCount\nFailed: $failedCount');
    return audit.toString();
  }

  List<StoryKnowledge> _resolveCharacter(StoryKnowledge entry, List<StoryKnowledge> existingCharacters) {
    final matches = <StoryKnowledge>{};
    
    final extTitleWords = entry.title.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toSet();
    
    for (final char in existingCharacters) {
      final existingTitleLower = char.title.toLowerCase();
      final existingKeywordsLower = char.keywords.map((k) => k.toLowerCase()).toSet();
      
      final entryTitleLower = entry.title.toLowerCase();
      final entryKeywordsLower = entry.keywords.map((k) => k.toLowerCase()).toSet();

      // 2. Exact keyword/alias match
      if (existingKeywordsLower.contains(entryTitleLower) || entryKeywordsLower.contains(existingTitleLower)) {
        matches.add(char);
        continue;
      }
      
      final charTitleWords = existingTitleLower.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toSet();

      // 3. Word-based Substring Match (Title)
      // Require one title to be a subset of the other's words
      if (extTitleWords.every((w) => charTitleWords.contains(w)) || 
          charTitleWords.every((w) => extTitleWords.contains(w))) {
        matches.add(char);
        continue;
      }

      // 4. Word-based Substring Match (Keywords)
      bool keywordWordMatch = false;
      for (final kw in existingKeywordsLower) {
         final kwWords = kw.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toSet();
         // Only match if extracted title is a subset of the keyword. 
         // We do not match if the keyword is a subset of the extracted title (e.g. keyword 'John' should not match title 'John Doe')
         if (extTitleWords.every((w) => kwWords.contains(w))) {
            keywordWordMatch = true;
            break;
         }
      }
      if (keywordWordMatch) {
         matches.add(char);
         continue;
      }
    }
    
    return matches.toList();
  }

  String _mergeContent(String existing, String extracted) {
    final existingLower = existing.toLowerCase();
    
    // Split extracted into facts/sentences (simple heuristic: split by newlines)
    final extractedLines = extracted.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    
    final newFacts = <String>[];
    for (final line in extractedLines) {
       if (!existingLower.contains(line.toLowerCase())) {
          newFacts.add(line);
       }
    }
    
    if (newFacts.isEmpty) return existing;
    
    return existing + (existing.isNotEmpty ? '\n' : '') + newFacts.join('\n');
  }

  @override
  Stream<List<StoryKnowledge>> watchEntries(String chatId) {
    return _datasource.watchEntriesForChat(chatId).map((rows) {
      return rows.map(_mapToEntity).toList();
    });
  }

  StoryKnowledge _mapToEntity(StoryKnowledgeTableData row) {
    List<String> keywords = [];
    try {
      final decoded = jsonDecode(row.keywordsJson);
      if (decoded is List) {
        keywords = decoded.cast<String>();
      }
    } catch (_) {}

    return StoryKnowledge(
      id: row.id,
      chatId: row.chatId,
      category: row.category,
      title: row.title,
      content: row.content,
      keywords: keywords,
      importance: ImportanceExtension.fromValue(row.importance),
      pinned: row.pinned,
      source: row.source,
      confidence: row.confidence,
      lastChunkIndex: row.lastChunkIndex,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  StoryKnowledgeTableCompanion _mapToCompanion(StoryKnowledge entry) {
    return StoryKnowledgeTableCompanion(
      id: Value(entry.id),
      chatId: Value(entry.chatId),
      category: Value(entry.category),
      title: Value(entry.title),
      content: Value(entry.content),
      keywordsJson: Value(jsonEncode(entry.keywords)),
      importance: Value(entry.importance.toValue()),
      pinned: Value(entry.pinned),
      source: Value(entry.source),
      confidence: Value(entry.confidence),
      lastChunkIndex: Value(entry.lastChunkIndex),
      createdAt: Value(entry.createdAt),
      updatedAt: Value(entry.updatedAt),
    );
  }
}
