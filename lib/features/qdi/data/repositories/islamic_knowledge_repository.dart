import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../../prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import '../../domain/utils/qdi_parser.dart';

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

  IslamicKnowledgeRepositoryImpl(this._db);

  @override
  Future<String?> getAyahText(int surah, int ayah) async {
    final query = _db.select(_db.ayahTable).join([
      innerJoin(_db.surahTable, _db.surahTable.id.equalsExp(_db.ayahTable.surahId)),
    ])..where(_db.surahTable.id.equals(surah) & _db.ayahTable.verseNumber.equals(ayah));

    final result = await query.getSingleOrNull();
    if (result != null) {
      final ayahData = result.readTable(_db.ayahTable);
      final surahData = result.readTable(_db.surahTable);
      return '[Quran ${surahData.nameEnglish} $surah:$ayah] ${ayahData.textArabic}\nTranslation: ${ayahData.textEnglish ?? ''}';
    }
    return null;
  }

  @override
  Future<String?> getHadithText(String collection, int book, int number) async {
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

    return null;
  }

  @override
  Future<List<RetrievedEntry>> searchAyahs(String query, {int limit = 10}) async {
    if (query.trim().isEmpty) return [];

    final cleanQuery = '%${query.trim().toLowerCase()}%';
    final sqlQuery = _db.select(_db.ayahTable).join([
      innerJoin(_db.surahTable, _db.surahTable.id.equalsExp(_db.ayahTable.surahId)),
    ])
      ..where(
        _db.ayahTable.textEnglish.lower().like(cleanQuery) |
        _db.ayahTable.textArabic.like(cleanQuery) |
        _db.surahTable.nameEnglish.lower().like(cleanQuery) |
        _db.surahTable.nameTranslated.lower().like(cleanQuery),
      )
      ..limit(limit);

    final rows = await sqlQuery.get();
    final List<RetrievedEntry> entries = [];

    for (final row in rows) {
      final ayah = row.readTable(_db.ayahTable);
      final surah = row.readTable(_db.surahTable);
      final title = 'Quran ${surah.nameEnglish} (${surah.id}:${ayah.verseNumber})';
      final content = '${ayah.textArabic}\nTranslation: ${ayah.textEnglish ?? ''}';
      final estimatedTokens = (content.length / 3.8).ceil();

      entries.add(RetrievedEntry(
        title: title,
        content: content,
        category: 'Quran',
        source: 'quran',
        score: 85, // Primary divine revelation baseline priority
        tokenCount: estimatedTokens,
        matchedKeyword: query,
        matchReason: 'Direct Quran verse text match for "$query"',
        baseScore: 85,
        specificityMultiplier: 1.2,
        passedThreshold: true,
        retrievalOrigin: 'qdi_quran_search',
      ));
    }

    return entries;
  }

  @override
  Future<List<RetrievedEntry>> searchHadiths(String query, {String? collection, int limit = 10}) async {
    if (query.trim().isEmpty) return [];

    final cleanQuery = '%${query.trim().toLowerCase()}%';
    var sqlQuery = _db.select(_db.hadithTable)
      ..where((t) {
        final textMatch = t.textEnglish.lower().like(cleanQuery) |
            t.textArabic.like(cleanQuery) |
            t.narrator.lower().like(cleanQuery);
        if (collection != null && collection.isNotEmpty) {
          return textMatch & t.collectionId.equals(collection);
        }
        return textMatch;
      })
      ..limit(limit);

    final rows = await sqlQuery.get();
    final List<RetrievedEntry> entries = [];

    for (final hadith in rows) {
      final title = 'Hadith [${hadith.collectionId}, Book ${hadith.bookId}, #${hadith.hadithNumber}]';
      final grade = hadith.grade ?? 'Unspecified';
      final narrator = hadith.narrator != null ? 'Narrated by ${hadith.narrator}: ' : '';
      final content = '[Grade: $grade] $narrator${hadith.textArabic}\nTranslation: ${hadith.textEnglish ?? ''}';
      final estimatedTokens = (content.length / 3.8).ceil();

      int baseScore = 70;
      final gradeLower = grade.toLowerCase();
      if (gradeLower.contains('sahih')) {
        baseScore = 80;
      } else if (gradeLower.contains('hasan')) {
        baseScore = 65;
      } else if (gradeLower.contains('daif') || gradeLower.contains("da'if")) {
        baseScore = 40;
      }

      entries.add(RetrievedEntry(
        title: title,
        content: content,
        category: 'Hadith',
        source: 'hadith',
        score: baseScore,
        tokenCount: estimatedTokens,
        matchedKeyword: query,
        matchReason: 'Hadith search match in ${hadith.collectionId} (Grade: $grade)',
        baseScore: baseScore,
        specificityMultiplier: 1.1,
        passedThreshold: true,
        retrievalOrigin: 'qdi_hadith_search',
      ));
    }

    return entries;
  }

  @override
  Future<List<RetrievedEntry>> searchAll(String query, {int limit = 15}) async {
    final ayahs = await searchAyahs(query, limit: limit);
    final hadiths = await searchHadiths(query, limit: limit);

    final all = [...ayahs, ...hadiths];
    all.sort((a, b) => b.score.compareTo(a.score));

    if (all.length > limit) {
      return all.sublist(0, limit);
    }
    return all;
  }
}
