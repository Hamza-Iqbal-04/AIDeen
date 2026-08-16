import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/features/prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import 'package:aideen/features/prompt_engine/domain/services/madhab_filter.dart';
import 'package:aideen/features/prompt_engine/domain/services/contradiction_detector.dart';
import 'package:aideen/features/prompt_engine/domain/services/evidence_block_builder.dart';
import 'package:aideen/features/prompt_engine/domain/models/evidence_state.dart';

void main() {
  group('Phase 7: Madhhab Modes & Comparative Jurisprudence Tests', () {
    final quranEntry = RetrievedEntry(
      title: 'Quran 2:255 (Ayat al-Kursi)',
      content: 'Allahu la ilaha illa Huwa...',
      category: 'Quran',
      source: 'quran',
      score: 100,
      tokenCount: 40,
    );

    final hadithEntry = RetrievedEntry(
      title: 'Sahih al-Bukhari #1',
      content: 'Actions are by intentions...',
      category: 'Hadith',
      source: 'hadith',
      score: 95,
      tokenCount: 30,
    );

    final hanafiEntry = RetrievedEntry(
      title: 'Wudu Rulings: Bleeding (Hanafi)',
      content: 'In the Hanafi school (Al-Hidayah), flowing blood from any wound invalidates wudu.',
      category: 'Fiqh Hanafi',
      source: 'lore',
      score: 70,
      tokenCount: 35,
    );

    final shafiiEntry = RetrievedEntry(
      title: 'Wudu Rulings: Bleeding (Shafi\'i)',
      content: 'In the Shafi\'i school (Al-Majmu), bleeding from non-private parts does not break wudu.',
      category: 'Fiqh Shafi\'i',
      source: 'lore',
      score: 70,
      tokenCount: 35,
    );

    final malikiEntry = RetrievedEntry(
      title: 'Wudu Rulings: Bleeding (Maliki)',
      content: 'In the Maliki school (Mukhtasar Khalil), bleeding does not invalidate ritual purity.',
      category: 'Fiqh Maliki',
      source: 'lore',
      score: 70,
      tokenCount: 35,
    );

    final hanbaliEntry = RetrievedEntry(
      title: 'Wudu Rulings: Bleeding (Hanbali)',
      content: 'In the Hanbali school (Al-Mughni), copious flowing blood invalidates wudu.',
      category: 'Fiqh Hanbali',
      source: 'lore',
      score: 70,
      tokenCount: 35,
    );

    test('Single Madhhab mode boosts selected school and preserves foundational sources', () {
      final entries = [
        quranEntry,
        hadithEntry,
        shafiiEntry,
        hanafiEntry,
        malikiEntry,
        hanbaliEntry,
      ];

      final filtered = MadhabFilter.apply(
        entries: entries,
        activeMadhhabMode: 'hanafi',
      );

      // Hanafi should be boosted (score 70 + 35 = 105), making it highest score among fiqh entries
      final topFiqhEntry = filtered.firstWhere((e) => e.category.contains('Hanafi') || e.title.contains('Hanafi'));
      expect(topFiqhEntry.score, equals(105));
      expect(topFiqhEntry.matchReason, contains('Boosted for Hanafi school'));

      // Foundational Quran & Hadith entries should not be penalized
      final quranInResult = filtered.firstWhere((e) => e.source == 'quran');
      expect(quranInResult.score, equals(100));

      // Non-targeted schools should have minor de-prioritization (70 * 0.70 = 49)
      final shafiiInResult = filtered.firstWhere((e) => e.category.contains('Shafi'));
      expect(shafiiInResult.score, equals(49));
    });

    test('Comparative Fiqh mode interleaves top entries across all 4 schools fairly', () {
      final entries = [
        quranEntry,
        hadithEntry,
        hanafiEntry,
        shafiiEntry,
        malikiEntry,
        hanbaliEntry,
      ];

      final comparative = MadhabFilter.apply(
        entries: entries,
        activeMadhhabMode: 'compare',
      );

      // Foundational entries should be first
      expect(comparative[0].source, equals('quran'));
      expect(comparative[1].source, equals('hadith'));

      // The next 4 items should represent all 4 distinct schools (Hanafi, Maliki, Shafi'i, Hanbali)
      final schoolsRepresented = comparative
          .skip(2)
          .take(4)
          .map((e) => MadhabFilter.detectEntryMadhhab(e))
          .toSet();

      expect(schoolsRepresented, containsAll(['hanafi', 'maliki', 'shafii', 'hanbali']));
    });

    test('ContradictionDetector detects cross-school ikhtilaf and tags entries', () {
      final entries = [
        hanafiEntry,
        shafiiEntry,
        malikiEntry,
      ];

      final analysis = ContradictionDetector.analyze(entries);
      expect(analysis.hasMultiplePositions, isTrue);
      expect(analysis.detectedSchools, containsAll(['hanafi', 'shafii', 'maliki']));

      // Tagged entries should have uppercase school indicators
      for (final entry in analysis.taggedEntries) {
        expect(entry.category, matches(r'\[(HANAFI|SHAFII|MALIKI|HANBALI)\]'));
      }
    });

    test('EvidenceBlockBuilder formats comparative fiqh instructions and Madhhab labels', () {
      final entries = [
        quranEntry,
        hanafiEntry,
        shafiiEntry,
      ];

      final result = EvidenceBlockBuilder.build(
        entries: entries,
        activeMadhhabMode: 'compare',
      );

      expect(result.evidenceState, equals(EvidenceState.highEvidence));
      expect(result.formattedBlock, contains('[COMPARATIVE FIQH MODE — SCHOLARLY DIFFERENCES (IKHTILAF)]'));
      expect(result.formattedBlock, contains('Madhhab: Hanafi'));
      expect(result.formattedBlock, contains('Madhhab: Shafii'));
      expect(result.formattedBlock, contains('Madhhab: Quranic Canonical Source'));
    });

    test('EvidenceBlockBuilder formats single Madhhab focus header', () {
      final entries = [
        quranEntry,
        hanafiEntry,
      ];

      final result = EvidenceBlockBuilder.build(
        entries: entries,
        activeMadhhabMode: 'hanafi',
      );

      expect(result.formattedBlock, contains('[MADHHAB FOCUS: Hanafi School]'));
      expect(result.formattedBlock, contains('The user has requested jurisprudence according to the Hanafi school'));
    });

    test('Madhhab normalization handles Arabic and English variations', () {
      expect(MadhabFilter.normalizeMadhhab('Hanafi'), equals('hanafi'));
      expect(MadhabFilter.normalizeMadhhab('حنفي'), equals('hanafi'));
      expect(MadhabFilter.normalizeMadhhab('Shafi\'i'), equals('shafii'));
      expect(MadhabFilter.normalizeMadhhab('شافعي'), equals('shafii'));
      expect(MadhabFilter.normalizeMadhhab('Maliki'), equals('maliki'));
      expect(MadhabFilter.normalizeMadhhab('مالكي'), equals('maliki'));
      expect(MadhabFilter.normalizeMadhhab('Hanbali'), equals('hanbali'));
      expect(MadhabFilter.normalizeMadhhab('حنبلي'), equals('hanbali'));
      expect(MadhabFilter.normalizeMadhhab('comparative'), equals('compare'));
      expect(MadhabFilter.normalizeMadhhab('unknown_school'), equals('general'));
    });
  });
}
