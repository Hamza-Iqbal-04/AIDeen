import '../../../qdi/domain/utils/qdi_parser.dart';

enum IslamicTopic {
  quran,
  hadith,
  fiqh,
  aqidah,
  seerah,
  fatwa,
  contemporary,
  general,
}

class IslamicQueryAnalysis {
  final String rawQuery;
  final Set<IslamicTopic> primaryTopics;
  final String? madhhabSignal; // 'hanafi', 'maliki', 'shafii', 'hanbali', 'compare', null
  final bool isControversial;
  final bool requiresRecency;
  final ParsedCitation? directCitation;
  final List<String> extractedKeywords;

  const IslamicQueryAnalysis({
    required this.rawQuery,
    required this.primaryTopics,
    this.madhhabSignal,
    this.isControversial = false,
    this.requiresRecency = false,
    this.directCitation,
    this.extractedKeywords = const [],
  });

  bool get hasDirectCitation =>
      directCitation != null && directCitation!.type != IslamicSourceType.unknown;

  bool get isContemporary =>
      requiresRecency || primaryTopics.contains(IslamicTopic.contemporary);

  @override
  String toString() {
    return 'IslamicQueryAnalysis(topics: $primaryTopics, madhhab: $madhhabSignal, '
        'controversial: $isControversial, recency: $requiresRecency, citation: $directCitation)';
  }
}

class IslamicQueryAnalyzer {
  static const Set<String> _quranKeywords = {
    'quran', 'qur\'an', 'koran', 'surah', 'ayah', 'ayat', 'verse', 'tafsir',
    'fatiha', 'baqarah', 'kahf', 'yasin', 'mulk', 'ikhlas', 'kursi',
  };

  static const Set<String> _hadithKeywords = {
    'hadith', 'hadeeth', 'sunnah', 'bukhari', 'muslim', 'tirmidhi',
    'abu dawud', 'abudawud', 'nasai', 'nasa\'i', 'ibn majah', 'nawawi',
    'riyad', 'isnad', 'matn', 'sahih', 'hasan', 'daif', 'qudsi',
  };

  static const Set<String> _fiqhKeywords = {
    'salah', 'salat', 'prayer', 'wudu', 'ablution', 'ghusl', 'taharah', 'cleanliness',
    'fasting', 'sawm', 'ramadan', 'zakat', 'zakah', 'charity', 'sadaqah', 'hajj',
    'umrah', 'pilgrimage', 'nikah', 'marriage', 'talaq', 'divorce', 'halal',
    'haram', 'makruh', 'mustahabb', 'fard', 'wajib', 'riba', 'interest', 'inheritance',
  };

  static const Set<String> _aqidahKeywords = {
    'tawheed', 'tawhid', 'monotheism', 'iman', 'faith', 'shirk', 'angels', 'malaika',
    'qadar', 'destiny', 'predestination', 'hereafter', 'akhirah', 'jannah', 'jahannam',
    'paradise', 'hell', 'resurrection', 'day of judgment', 'qiyamah', 'prophethood',
  };

  static const Set<String> _seerahKeywords = {
    'seerah', 'sirah', 'prophet', 'messenger', 'muhammad', 'sahaba', 'companions',
    'abu bakr', 'umar', 'uthman', 'ali', 'khalifa', 'caliph', 'caliphate',
    'badr', 'uhud', 'khandaq', 'hijrah', 'makkah', 'mecca', 'madinah', 'medina',
  };

  static const Set<String> _fatwaKeywords = {
    'ruling', 'permissible', 'allowed', 'forbidden', 'is it halal', 'is it haram',
    'fatwa', 'can i', 'should i', 'valid', 'invalid', 'nullify', 'breaks',
  };

  static const Set<String> _contemporaryKeywords = {
    'crypto', 'cryptocurrency', 'bitcoin', 'ethereum', 'ai', 'artificial intelligence',
    'organ donation', 'ivf', 'cloning', 'stocks', 'trading', 'forex', 'insurance',
    'mortgage', 'digital art', 'nft', 'nisab rate', 'modern', 'online', 'contemporary',
    'synthetic', 'lab-grown', 'lab grown', 'bioethics', 'medical', 'inhaler', 'inhalers', 'cultivated',
  };

  static const Set<String> _controversialKeywords = {
    'moon sighting', 'moonsighting', 'music', 'musical instruments', 'photography',
    'drawing pictures', 'mawlid', 'milad', 'tawassul', 'intercession', 'bidah',
    'innovation', 'celebrating', 'three talaq', 'voting in democracy',
  };

  static IslamicQueryAnalysis analyze(String query) {
    final lower = query.toLowerCase().trim();
    final topics = <IslamicTopic>{};

    // 1. Direct Citation Extraction
    final directCitation = QDIParser.parseCitation(query);
    if (directCitation.type == IslamicSourceType.quran) {
      topics.add(IslamicTopic.quran);
    } else if (directCitation.type == IslamicSourceType.hadith) {
      topics.add(IslamicTopic.hadith);
    }

    // 2. Topic Detection
    final words = lower.split(RegExp(r'[\s,?.!;:()\[\]"\-]+')).where((w) => w.isNotEmpty).toList();

    for (final word in words) {
      if (_quranKeywords.contains(word)) topics.add(IslamicTopic.quran);
      if (_hadithKeywords.contains(word)) topics.add(IslamicTopic.hadith);
      if (_fiqhKeywords.contains(word)) topics.add(IslamicTopic.fiqh);
      if (_aqidahKeywords.contains(word)) topics.add(IslamicTopic.aqidah);
      if (_seerahKeywords.contains(word)) topics.add(IslamicTopic.seerah);
      if (_fatwaKeywords.contains(word)) topics.add(IslamicTopic.fatwa);
      if (_contemporaryKeywords.contains(word)) topics.add(IslamicTopic.contemporary);
    }

    // Compound checks
    if (lower.contains('abu dawud') || lower.contains('ibn majah')) {
      topics.add(IslamicTopic.hadith);
    }
    if (lower.contains('abu bakr') || lower.contains('day of judgment')) {
      topics.add(IslamicTopic.seerah);
    }
    if (lower.contains('is it halal') || lower.contains('is it haram') || lower.contains('does it break')) {
      topics.add(IslamicTopic.fatwa);
    }

    if (topics.isEmpty) {
      topics.add(IslamicTopic.general);
    }

    // 3. Madhhab Signal
    String? madhhabSignal;
    if (lower.contains('compare') ||
        lower.contains('differences of opinion') ||
        lower.contains('all schools') ||
        lower.contains('four madhhabs') ||
        lower.contains('four schools') ||
        lower.contains('difference between')) {
      madhhabSignal = 'compare';
    } else if (lower.contains('hanafi')) {
      madhhabSignal = 'hanafi';
    } else if (lower.contains('maliki')) {
      madhhabSignal = 'maliki';
    } else if (lower.contains('shafii') || lower.contains('shafi\'i') || lower.contains('shafi')) {
      madhhabSignal = 'shafii';
    } else if (lower.contains('hanbali')) {
      madhhabSignal = 'hanbali';
    }

    // 4. Controversy Flag
    bool isControversial = false;
    for (final term in _controversialKeywords) {
      if (lower.contains(term)) {
        isControversial = true;
        break;
      }
    }

    // 5. Recency Flag
    bool requiresRecency = topics.contains(IslamicTopic.contemporary);
    final yearMatches = RegExp(r'\b(202[4-9]|20[3-9]\d)\b').allMatches(lower);
    if (yearMatches.isNotEmpty) {
      requiresRecency = true;
    }

    return IslamicQueryAnalysis(
      rawQuery: query,
      primaryTopics: topics,
      madhhabSignal: madhhabSignal,
      isControversial: isControversial,
      requiresRecency: requiresRecency,
      directCitation: directCitation.type != IslamicSourceType.unknown ? directCitation : null,
      extractedKeywords: words,
    );
  }
}
