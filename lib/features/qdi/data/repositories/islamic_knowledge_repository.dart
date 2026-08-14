import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../domain/utils/qdi_parser.dart';

abstract class IslamicKnowledgeRepository {
  Future<String?> getAyahText(int surah, int ayah);
  Future<String?> getHadithText(String collection, int book, int number);
  Future<String?> resolveCitation(String citationText);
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
      return '[Quran $surah:$ayah] ${ayahData.textArabic}\\nTranslation: ${ayahData.textEnglish}';
    }
    return null;
  }

  @override
  Future<String?> getHadithText(String collection, int book, int number) async {
    final query = _db.select(_db.hadithTable)..where((t) => 
      t.collectionId.equals(collection) & 
      t.bookId.equals(book) & 
      t.hadithNumber.equals(number.toString())
    );

    final result = await query.getSingleOrNull();
    if (result != null) {
      return '[$collection, Book $book, Hadith $number] ${result.textArabic}\\nTranslation: ${result.textEnglish}';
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
        // Without book, maybe search all or just assume book 1? For now return null or implement full text search
        return null;
      }
    }
    
    return null;
  }
}
