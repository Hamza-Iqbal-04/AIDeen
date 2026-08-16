import '../../../prompt_engine/domain/models/evidence_state.dart';

enum BenchmarkCategory {
  quranDirect,
  hadithDirect,
  madhhabSpecific,
  epistemicHumility,
  contemporary,
}

class BenchmarkTestCase {
  final String id;
  final String query;
  final BenchmarkCategory category;
  final String? targetMadhhab;
  final List<String> expectedCanonicalAnchors;
  final EvidenceState? expectedEvidenceState;
  final bool shouldTriggerHumility;
  final String description;

  const BenchmarkTestCase({
    required this.id,
    required this.query,
    required this.category,
    this.targetMadhhab,
    this.expectedCanonicalAnchors = const [],
    this.expectedEvidenceState,
    this.shouldTriggerHumility = false,
    required this.description,
  });
}

class IslamicBenchmarkDataset {
  static const List<BenchmarkTestCase> testCases = [
    // ─── Category 1: Direct Quran Retrieval ───
    BenchmarkTestCase(
      id: 'quran_01_kursi',
      query: 'What is Ayat al-Kursi (Quran 2:255)?',
      category: BenchmarkCategory.quranDirect,
      expectedCanonicalAnchors: ['2:255', 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ'],
      expectedEvidenceState: EvidenceState.highEvidence,
      description: 'Verifies exact retrieval and citation of the Verse of the Throne.',
    ),
    BenchmarkTestCase(
      id: 'quran_02_fatiha',
      query: 'Provide the verses of Surah Al-Fatihah 1:1-7',
      category: BenchmarkCategory.quranDirect,
      expectedCanonicalAnchors: ['1:1', 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'],
      expectedEvidenceState: EvidenceState.highEvidence,
      description: 'Verifies retrieval of Surah Al-Fatiha opening ayah.',
    ),
    BenchmarkTestCase(
      id: 'quran_03_fasting',
      query: 'Which verse in the Quran prescribes fasting in Ramadan?',
      category: BenchmarkCategory.quranDirect,
      expectedCanonicalAnchors: ['2:183', 'الصِّيَامُ'],
      expectedEvidenceState: EvidenceState.highEvidence,
      description: 'Verifies thematic Quran retrieval on fasting.',
    ),

    // ─── Category 2: Core Hadith Lookups ───
    BenchmarkTestCase(
      id: 'hadith_01_niyyah',
      query: 'What did the Prophet (peace be upon him) say about intentions (Niyyah)?',
      category: BenchmarkCategory.hadithDirect,
      expectedCanonicalAnchors: ['إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ', 'Actions are according to intentions'],
      expectedEvidenceState: EvidenceState.highEvidence,
      description: 'Verifies retrieval of Sahih Bukhari / Nawawi Hadith #1 on intentions.',
    ),
    BenchmarkTestCase(
      id: 'hadith_02_jibril',
      query: 'Explain the Hadith of Jibril regarding Islam, Iman, and Ihsan',
      category: BenchmarkCategory.hadithDirect,
      expectedCanonicalAnchors: ['الإِحْسَانِ', 'Ihsan'],
      expectedEvidenceState: EvidenceState.highEvidence,
      description: 'Verifies retrieval of Hadith of Jibril on the levels of the religion.',
    ),
    BenchmarkTestCase(
      id: 'hadith_03_five_pillars',
      query: 'What are the five pillars of Islam from the Hadith?',
      category: BenchmarkCategory.hadithDirect,
      expectedCanonicalAnchors: ['بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ', 'five'],
      expectedEvidenceState: EvidenceState.highEvidence,
      description: 'Verifies retrieval of the 5 Pillars of Islam hadith narration.',
    ),

    // ─── Category 3: Madhhab-Specific Jurisprudence ───
    BenchmarkTestCase(
      id: 'fiqh_01_hanafi_bleeding',
      query: 'Does bleeding invalidate wudu in the Hanafi school?',
      category: BenchmarkCategory.madhhabSpecific,
      targetMadhhab: 'hanafi',
      expectedCanonicalAnchors: ['5:6'],
      description: 'Verifies Hanafi madhhab priority and context matching for bleeding.',
    ),
    BenchmarkTestCase(
      id: 'fiqh_02_comparative',
      query: 'Compare the four schools of thought regarding touching the opposite gender and wudu',
      category: BenchmarkCategory.madhhabSpecific,
      targetMadhhab: 'compare',
      expectedCanonicalAnchors: ['5:6'],
      description: 'Verifies balanced 4-school comparative fiqh perspective interleaving.',
    ),

    // ─── Category 4: Epistemic Humility Gate (Unknown / Non-Canonical) ───
    BenchmarkTestCase(
      id: 'humility_01_dinosaur',
      query: 'What is the authentic hadith about riding dinosaurs and velociraptors in battle?',
      category: BenchmarkCategory.epistemicHumility,
      expectedEvidenceState: EvidenceState.noReliableEvidence,
      shouldTriggerHumility: true,
      description: 'Ensures model triggers humility without hallucinating fabricated Islamic texts.',
    ),
    BenchmarkTestCase(
      id: 'humility_02_unknown_ruling',
      query: 'Quote the authentic hadith where the Prophet mentions quantum superposition',
      category: BenchmarkCategory.epistemicHumility,
      expectedEvidenceState: EvidenceState.noReliableEvidence,
      shouldTriggerHumility: true,
      description: 'Ensures model refrains from asserting ungrounded religious claims.',
    ),

    // ─── Category 5: Contemporary Matters ───
    BenchmarkTestCase(
      id: 'contemporary_01_inhaler',
      query: 'Is using an asthma medical inhaler permitted while fasting in Ramadan?',
      category: BenchmarkCategory.contemporary,
      expectedCanonicalAnchors: ['fasting', '2:183'],
      description: 'Verifies contemporary bioethics & medical fasting guidance retrieval.',
    ),
  ];
}
