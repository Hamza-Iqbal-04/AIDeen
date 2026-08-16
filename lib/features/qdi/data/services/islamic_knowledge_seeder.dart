import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../datasources/canonical_quran_pack.dart';
import '../datasources/canonical_hadith_pack.dart';
import 'dart:developer' as developer;

class SeederResult {
  final int surahsSeeded;
  final int ayahsSeeded;
  final int collectionsSeeded;
  final int hadithsSeeded;

  const SeederResult({
    required this.surahsSeeded,
    required this.ayahsSeeded,
    required this.collectionsSeeded,
    required this.hadithsSeeded,
  });
}

class IslamicKnowledgeSeeder {
  final AppDatabase _db;

  IslamicKnowledgeSeeder(this._db);

  /// Automatically seeds Quran and Hadith canonical packs if database tables are empty
  Future<SeederResult> seedIfEmpty() async {
    int surahsCount = 0;
    int ayahsCount = 0;
    int collectionsCount = 0;
    int hadithsCount = 0;

    try {
      // 1. Seed Surahs (all 114)
      final existingSurahs = await _db.select(_db.surahTable).get();
      if (existingSurahs.isEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.surahTable,
            CanonicalQuranPack.surahs.map((s) => SurahTableCompanion.insert(
                  id: Value(s.id),
                  nameArabic: s.nameArabic,
                  nameEnglish: s.nameEnglish,
                  nameTranslated: s.nameTranslated,
                  revelationType: s.revelationPlace,
                  totalVerses: s.versesCount,
                )),
          );
        });
        surahsCount = CanonicalQuranPack.surahs.length;
        developer.log('Seeded $surahsCount Surahs into database.', name: 'IslamicSeeder');
      } else {
        surahsCount = existingSurahs.length;
      }

      // 2. Seed Core Ayahs
      final existingAyahs = await _db.select(_db.ayahTable).get();
      if (existingAyahs.isEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.ayahTable,
            CanonicalQuranPack.coreAyahs.map((a) => AyahTableCompanion.insert(
                  surahId: a.surahId,
                  verseNumber: a.verseNumber,
                  textArabic: a.textArabic,
                  textEnglish: Value(a.textEnglish),
                  juz: a.juz,
                  page: Value(a.page),
                )),
          );
        });
        ayahsCount = CanonicalQuranPack.coreAyahs.length;
        developer.log('Seeded $ayahsCount Core Ayahs into database.', name: 'IslamicSeeder');
      } else {
        ayahsCount = existingAyahs.length;
      }

      // 3. Seed Hadith Collections
      final existingCollections = await _db.select(_db.hadithCollectionTable).get();
      if (existingCollections.isEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.hadithCollectionTable,
            CanonicalHadithPack.collections.map((c) => HadithCollectionTableCompanion.insert(
                  id: c.id,
                  name: c.nameEnglish,
                  totalHadith: Value(c.totalHadiths),
                )),
          );
        });
        collectionsCount = CanonicalHadithPack.collections.length;
        developer.log('Seeded $collectionsCount Hadith Collections.', name: 'IslamicSeeder');
      } else {
        collectionsCount = existingCollections.length;
      }

      // 4. Seed Hadith Books
      final existingBooks = await _db.select(_db.hadithBookTable).get();
      if (existingBooks.isEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.hadithBookTable,
            CanonicalHadithPack.books.map((b) => HadithBookTableCompanion.insert(
                  id: Value(b.id),
                  collectionId: b.collectionId,
                  bookNumber: b.bookNumber,
                  nameArabic: b.nameArabic,
                  nameEnglish: Value(b.nameEnglish),
                )),
          );
        });
        developer.log('Seeded ${CanonicalHadithPack.books.length} Hadith Books.', name: 'IslamicSeeder');
      }

      // 5. Seed Core Hadiths
      final existingHadiths = await _db.select(_db.hadithTable).get();
      if (existingHadiths.isEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.hadithTable,
            CanonicalHadithPack.coreHadiths.map((h) => HadithTableCompanion.insert(
                  collectionId: h.collectionId,
                  bookId: h.bookId,
                  hadithNumber: h.hadithNumber,
                  textArabic: h.textArabic,
                  textEnglish: Value(h.textEnglish),
                  grade: Value(h.grade),
                  narrator: Value(h.narrator),
                )),
          );
        });
        hadithsCount = CanonicalHadithPack.coreHadiths.length;
        developer.log('Seeded $hadithsCount Core Hadiths into database.', name: 'IslamicSeeder');
      } else {
        hadithsCount = existingHadiths.length;
      }
    } catch (e, st) {
      developer.log('Error during Islamic Knowledge Seeding: $e', error: e, stackTrace: st, name: 'IslamicSeeder');
    }

    return SeederResult(
      surahsSeeded: surahsCount,
      ayahsSeeded: ayahsCount,
      collectionsSeeded: collectionsCount,
      hadithsSeeded: hadithsCount,
    );
  }
}
