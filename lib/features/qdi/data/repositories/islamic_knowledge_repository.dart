import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../../prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import '../../domain/utils/qdi_parser.dart';
import '../services/islamic_knowledge_seeder.dart';

abstract class IslamicKnowledgeRepository {
  Future<String?> getAyahText(int surah, int ayah);
  Future<String?> getHadithText(String collection, int book, int number);
  Future<String?> resolveCitation(String citationText);
  Future<List<RetrievedEntry>> searchAyahs(String query, {int limit = 10});
  Future<List<RetrievedEntry>> searchHadiths(String query, {String? collection, int limit = 10});
  Future<List<RetrievedEntry>> searchAll(String query, {int limit = 15});
}

class IslamicKnowledgeRepositoryImpl implements IslamicKnowledgeRepository {
  final AppDatabase _db;
  bool _initialized = false;
  static Map<String, dynamic>? _offlineQuranData;

  static Future<void> _loadOfflineQuranIfNeeded() async {
    if (_offlineQuranData != null) return;
    try {
      final jsonStr = await rootBundle.loadString('assets/data/quran_compact.json');
      _offlineQuranData = jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      try {
        final file = File('assets/data/quran_compact.json');
        if (await file.exists()) {
          final content = await file.readAsString();
          _offlineQuranData = jsonDecode(content) as Map<String, dynamic>;
        }
      } catch (_) {}
    }
  }

  static const Set<String> _stopwords = {
    'the', 'and', 'for', 'that', 'this', 'with', 'from', 'what', 'did', 'about',
    'which', 'who', 'whom', 'whose', 'where', 'when', 'why', 'how', 'all', 'any',
    'both', 'each', 'few', 'more', 'most', 'other', 'some', 'such', 'than', 'too',
    'very', 'can', 'will', 'just', 'should', 'now', 'are', 'was', 'were', 'have',
    'has', 'had', 'say', 'said', 'tell', 'show', 'give', 'into', 'upon', 'been',
    'saying', 'mention', 'mentions', 'quote', 'provide', 'explain', 'regarding',
    'prophet', 'messenger', 'hadith', 'hadeeth', 'verse', 'verses', 'surah',
    'ayah', 'quran', 'islamic', 'school', 'schools', 'thought', 'ruling', 'authentic',
  };

  IslamicKnowledgeRepositoryImpl(this._db);

  Future<void> _ensureSeeded() async {
    if (_initialized) return;
    try {
      await IslamicKnowledgeSeeder(_db).seedIfEmpty();
      _initialized = true;
    } catch (_) {}
  }

  @override
  Future<String?> getAyahText(int surah, int ayah) async {
    await _ensureSeeded();

    final query = _db.select(_db.ayahTable).join([
      innerJoin(_db.surahTable, _db.surahTable.id.equalsExp(_db.ayahTable.surahId)),
    ])..where(_db.surahTable.id.equals(surah) & _db.ayahTable.verseNumber.equals(ayah));

    final result = await query.getSingleOrNull();
    if (result != null) {
      final ayahData = result.readTable(_db.ayahTable);
      final surahData = result.readTable(_db.surahTable);
      return '[Quran ${surahData.nameEnglish} $surah:$ayah] ${ayahData.textArabic}\nTranslation: ${ayahData.textEnglish ?? ''}';
    }

    // 100% offline fallback: load from bundled complete 6,236 ayah dataset
    await _loadOfflineQuranIfNeeded();
    final key = '$surah:$ayah';
    if (_offlineQuranData != null && _offlineQuranData!.containsKey(key)) {
      final pair = _offlineQuranData![key] as List;
      final arabic = pair[0] as String;
      final english = pair[1] as String;

      final surahRow = await (_db.select(_db.surahTable)..where((t) => t.id.equals(surah))).getSingleOrNull();
      final surahName = surahRow?.nameEnglish ?? 'Surah $surah';

      // Cache into local SQLite ayah_table for future fast joins
      try {
        await _db.into(_db.ayahTable).insertOnConflictUpdate(
          AyahTableCompanion.insert(
            surahId: surah,
            verseNumber: ayah,
            textArabic: arabic,
            textEnglish: Value(english),
            juz: 1,
          ),
        );
      } catch (_) {}

      return '[Quran $surahName $surah:$ayah] $arabic\nTranslation: $english';
    }

    return null;
  }

  @override
  Future<String?> getHadithText(String collection, int book, int number) async {
    await _ensureSeeded();

    final query = _db.select(_db.hadithTable)
      ..where((t) =>
          t.collectionId.equals(collection) &
          t.bookId.equals(book) &
          t.hadithNumber.equals(number.toString()));

    final result = await query.getSingleOrNull();
    if (result != null) {
      return '[$collection, Book $book, Hadith $number] [Grade: ${result.grade ?? 'Unspecified'}] ${result.textArabic}\nTranslation: ${result.textEnglish ?? ''}';
    }
    return null;
  }

  @override
  Future<String?> resolveCitation(String citationText) async {
    await _ensureSeeded();

    final citation = QDIParser.parseCitation(citationText);

    if (citation.type == IslamicSourceType.quran) {
      if (citation.chapterOrSurah != null && citation.verseOrHadith != null) {
        return getAyahText(citation.chapterOrSurah!, citation.verseOrHadith!);
      }
    } else if (citation.type == IslamicSourceType.hadith) {
      if (citation.collection != null && citation.chapterOrSurah != null && citation.verseOrHadith != null) {
        return getHadithText(citation.collection!, citation.chapterOrSurah!, citation.verseOrHadith!);
      } else if (citation.collection != null && citation.verseOrHadith != null) {
        // Search by hadith number directly across books
        final query = _db.select(_db.hadithTable)
          ..where((t) =>
              t.collectionId.equals(citation.collection!) &
              t.hadithNumber.equals(citation.verseOrHadith.toString()))
          ..limit(1);
        final result = await query.getSingleOrNull();
        if (result != null) {
          return '[${citation.collection}, Book ${result.bookId}, Hadith ${result.hadithNumber}] [Grade: ${result.grade ?? 'Unspecified'}] ${result.textArabic}\nTranslation: ${result.textEnglish ?? ''}';
        }
      }
    }

    // Direct concept fallback for Ayat al-Kursi
    final lower = citationText.toLowerCase();
    if (lower.contains('kursi') || lower.contains('2:255') || lower.contains('2 255')) {
      return getAyahText(2, 255);
    }
    if (lower.contains('fatiha') || lower.contains('1:1')) {
      return getAyahText(1, 1);
    }

    return null;
  }

  @override
  Future<List<RetrievedEntry>> searchAyahs(String query, {int limit = 10}) async {
    await _ensureSeeded();
    final cleanTrim = query.trim();
    if (cleanTrim.isEmpty) return [];

    final cleanQuery = '%${cleanTrim.toLowerCase()}%';
    final meaningfulWords = cleanTrim
        .toLowerCase()
        .split(RegExp(r'[\s,?.!;:()\[\]"\-]+'))
        .where((w) => w.length >= 3 && !_stopwords.contains(w))
        .toList();

    if (meaningfulWords.isEmpty) return [];

    Expression<bool> whereClause = _db.ayahTable.textEnglish.lower().like(cleanQuery) |
        _db.ayahTable.textArabic.like(cleanQuery) |
        _db.surahTable.nameEnglish.lower().like(cleanQuery) |
        _db.surahTable.nameTranslated.lower().like(cleanQuery) |
        _db.surahTable.nameArabic.like(cleanQuery);

    for (final word in meaningfulWords.take(3)) {
      final cleanWord = '%$word%';
      whereClause = whereClause |
          _db.ayahTable.textEnglish.lower().like(cleanWord) |
          _db.ayahTable.textArabic.like(cleanWord) |
          _db.surahTable.nameEnglish.lower().like(cleanWord);
    }

    final sqlQuery = _db.select(_db.ayahTable).join([
      innerJoin(_db.surahTable, _db.surahTable.id.equalsExp(_db.ayahTable.surahId)),
    ])
      ..where(whereClause)
      ..limit(limit);

    final rows = await sqlQuery.get();
    final List<RetrievedEntry> entries = [];

    for (final row in rows) {
      final ayah = row.readTable(_db.ayahTable);
      final surah = row.readTable(_db.surahTable);
      final title = 'Quran ${surah.nameEnglish} (${surah.id}:${ayah.verseNumber})';
      final content = '[Quran ${surah.id}:${ayah.verseNumber}] ${ayah.textArabic}\nTranslation: ${ayah.textEnglish ?? ''}';

      entries.add(RetrievedEntry(
        title: title,
        content: content,
        category: 'Quran',
        source: 'quran',
        score: 110,
        tokenCount: (content.length / 3.8).ceil(),
        matchedKeyword: query,
        matchReason: 'QDI Quran Canonical Match',
        baseScore: 110,
        specificityMultiplier: 1.3,
        passedThreshold: true,
        retrievalOrigin: 'qdi_quran_db',
      ));
    }

    return entries;
  }

  @override
  Future<List<RetrievedEntry>> searchHadiths(String query, {String? collection, int limit = 10}) async {
    await _ensureSeeded();
    final cleanTrim = query.trim();
    if (cleanTrim.isEmpty) return [];

    final cleanQuery = '%${cleanTrim.toLowerCase()}%';
    final meaningfulWords = cleanTrim
        .toLowerCase()
        .split(RegExp(r'[\s,?.!;:()\[\]"\-]+'))
        .where((w) => w.length >= 3 && !_stopwords.contains(w))
        .toList();

    if (meaningfulWords.isEmpty && !RegExp(r'^\d+$').hasMatch(cleanTrim)) return [];

    Expression<bool> whereClause = _db.hadithTable.textEnglish.lower().like(cleanQuery) |
        _db.hadithTable.textArabic.like(cleanQuery) |
        _db.hadithTable.narrator.lower().like(cleanQuery) |
        _db.hadithTable.hadithNumber.equals(cleanTrim);

    for (final word in meaningfulWords.take(3)) {
      final cleanWord = '%$word%';
      whereClause = whereClause |
          _db.hadithTable.textEnglish.lower().like(cleanWord) |
          _db.hadithTable.textArabic.like(cleanWord);
    }

    var sqlQuery = _db.select(_db.hadithTable)..where((t) => whereClause);

    if (collection != null && collection.isNotEmpty) {
      sqlQuery = sqlQuery..where((t) => t.collectionId.equals(collection));
    }

    sqlQuery = sqlQuery..limit(limit);

    final rows = await sqlQuery.get();
    final List<RetrievedEntry> entries = [];

    for (final hadith in rows) {
      final collName = hadith.collectionId == 'nawawi40'
          ? 'An-Nawawi 40'
          : (hadith.collectionId == 'bukhari' ? 'Sahih al-Bukhari' : (hadith.collectionId == 'muslim' ? 'Sahih Muslim' : hadith.collectionId));
      final title = '$collName #${hadith.hadithNumber}';
      final content = '[$collName, Hadith ${hadith.hadithNumber}] [Grade: ${hadith.grade ?? 'Sahih'}] [Narrator: ${hadith.narrator ?? 'Companion'}]\n${hadith.textArabic}\nTranslation: ${hadith.textEnglish ?? ''}';

      entries.add(RetrievedEntry(
        title: title,
        content: content,
        category: 'Hadith $collName',
        source: 'hadith',
        score: 105,
        tokenCount: (content.length / 3.8).ceil(),
        matchedKeyword: query,
        matchReason: 'QDI Hadith Canonical Match ($collName)',
        baseScore: 105,
        specificityMultiplier: 1.2,
        passedThreshold: true,
        retrievalOrigin: 'qdi_hadith_db',
      ));
    }

    return entries;
  }

  @override
  Future<List<RetrievedEntry>> searchAll(String query, {int limit = 15}) async {
    await _ensureSeeded();
    final half = (limit / 2).ceil();
    final ayahs = await searchAyahs(query, limit: half);
    final hadiths = await searchHadiths(query, limit: half);

    return [...ayahs, ...hadiths];
  }
}
