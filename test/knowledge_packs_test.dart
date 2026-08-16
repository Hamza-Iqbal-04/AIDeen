import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:aideen/database/app_database.dart';
import 'package:aideen/features/qdi/data/services/islamic_knowledge_seeder.dart';
import 'package:aideen/features/qdi/data/repositories/islamic_knowledge_repository.dart';

void main() {
  group('Phase 9: Knowledge Packs & Canonical Seeder Tests', () {
    late AppDatabase db;
    late IslamicKnowledgeSeeder seeder;
    late IslamicKnowledgeRepository repository;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      seeder = IslamicKnowledgeSeeder(db);
      repository = IslamicKnowledgeRepositoryImpl(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('IslamicKnowledgeSeeder populates all 114 Surahs and Core Ayahs', () async {
      final result = await seeder.seedIfEmpty();

      expect(result.surahsSeeded, equals(114));
      expect(result.ayahsSeeded, greaterThanOrEqualTo(20));
      expect(result.collectionsSeeded, equals(3));
      expect(result.hadithsSeeded, greaterThanOrEqualTo(15));

      // Running seeder a second time should be idempotent (no duplicate inserts)
      final secondResult = await seeder.seedIfEmpty();
      expect(secondResult.surahsSeeded, equals(114));
    });

    test('IslamicKnowledgeRepository retrieves authentic Ayat al-Kursi (Quran 2:255)', () async {
      final ayahText = await repository.getAyahText(2, 255);

      expect(ayahText, isNotNull);
      expect(ayahText, contains('Al-Baqarah 2:255'));
      expect(ayahText, contains('اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ'));
      expect(ayahText, contains('Neither drowsiness overtakes Him nor sleep'));
    });

    test('IslamicKnowledgeRepository retrieves authentic Al-Fatiha (Quran 1:1)', () async {
      final ayahText = await repository.getAyahText(1, 1);

      expect(ayahText, isNotNull);
      expect(ayahText, contains('Al-Fatihah 1:1'));
      expect(ayahText, contains('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'));
    });

    test('IslamicKnowledgeRepository resolves canonical citations for Quran and Hadith', () async {
      // Direct Quran citation
      final quranResolved = await repository.resolveCitation('Quran 2:255');
      expect(quranResolved, isNotNull);
      expect(quranResolved, contains('2:255'));

      // Direct concept alias resolution for Ayat al-Kursi
      final conceptResolved = await repository.resolveCitation('Ayat al-Kursi');
      expect(conceptResolved, isNotNull);
      expect(conceptResolved, contains('اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ'));

      // Direct Hadith citation (Bukhari 1)
      final hadithResolved = await repository.resolveCitation('Bukhari 1');
      expect(hadithResolved, isNotNull);
      expect(hadithResolved, contains('إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ'));
      expect(hadithResolved, contains('Actions are according to intentions'));
    });

    test('IslamicKnowledgeRepository searches Ayahs and Hadiths by English & Arabic keywords', () async {
      // Search Quran for throne / Kursi
      final quranSearch = await repository.searchAyahs('Throne');
      expect(quranSearch.isNotEmpty, isTrue);
      expect(quranSearch.any((e) => e.title.contains('2:255')), isTrue);

      // Search Hadith for intentions / niyyah
      final hadithSearch = await repository.searchHadiths('intentions');
      expect(hadithSearch.isNotEmpty, isTrue);
      expect(hadithSearch.any((e) => e.title.contains('#1')), isTrue);
    });
  });
}
