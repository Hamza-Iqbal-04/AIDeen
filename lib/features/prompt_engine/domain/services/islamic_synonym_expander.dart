class IslamicSynonymExpander {
  static const Map<String, List<String>> _conceptClusters = {
    'ayat_al_kursi': [
      'ayat al-kursi',
      'ayatul kursi',
      'ayat al kursi',
      'verse of the throne',
      'throne verse',
      'quran 2:255',
      '2:255',
      'baqarah 255',
      'آية الكرسي',
    ],
    'fatiha': [
      'al-fatiha',
      'fatiha',
      'al fatiha',
      'the opening',
      'opening chapter',
      'surah 1',
      '1:1',
      'الفاتحة',
    ],
    'wudu': [
      'wudu',
      'wudhu',
      'wuzoo',
      'ablution',
      'minor ablution',
      'ritual purity',
      'taharah',
      'وضوء',
      'طهارة',
    ],
    'ghusl': [
      'ghusl',
      'major ablution',
      'full bath',
      'ritual bath',
      'janabah',
      'غسل',
      'جنابة',
    ],
    'salah': [
      'salah',
      'salat',
      'namaz',
      'prayer',
      'prostration',
      'sujood',
      'ruku',
      'tashahhud',
      'صلاة',
      'سجود',
      'ركوع',
    ],
    'sawm': [
      'sawm',
      'saum',
      'fasting',
      'fast',
      'roza',
      'ramadan',
      'suhoor',
      'iftar',
      'صوم',
      'صيام',
      'رمضان',
    ],
    'zakah': [
      'zakat',
      'zakah',
      'almsgiving',
      'alms',
      'charity',
      'sadaqah',
      'nisab',
      'زكاة',
      'صدقة',
    ],
    'hajj': [
      'hajj',
      'umrah',
      'pilgrimage',
      'tawaf',
      'sa\'i',
      'ihram',
      'makkah',
      'arafah',
      'حج',
      'عمرة',
      'إحرام',
    ],
    'niyyah': [
      'niyyah',
      'niyyat',
      'intention',
      'actions are by intention',
      'actions are judged by intentions',
      'bukhari 1',
      'نية',
      'الأعمال بالنيات',
    ],
    'nikah': [
      'nikah',
      'marriage',
      'matrimony',
      'mahr',
      'dowry',
      'wali',
      'divorce',
      'talaq',
      'نكاح',
      'زواج',
      'مهر',
      'طلاق',
    ],
    'riba': [
      'riba',
      'usury',
      'interest',
      'bank interest',
      'interest-bearing',
      'ربا',
      'فائدة',
    ],
    'jibril': [
      'jibril',
      'jibreel',
      'gabriel',
      'hadith of jibril',
      'hadith jibril',
      'islam iman ihsan',
      'ihsan',
      'iman',
      'levels of religion',
      'جبريل',
      'الإحسان',
      'الإيمان',
      'حديث جبريل',
    ],
    'five_pillars': [
      'five pillars',
      '5 pillars',
      'pillars of islam',
      'pillars',
      'arkan al-islam',
      'arkaan',
      'بني الإسلام على خمس',
      'أركان الإسلام',
      'bukhari 8',
      'nawawi 3',
    ],
    'anger': [
      'do not get angry',
      'do not become angry',
      'anger',
      'angry',
      'la taghdab',
      'control anger',
      'لا تغضب',
      'bukhari 6116',
      'nawawi 16',
    ],
    'halal_haram': [
      'halal is clear',
      'haram is clear',
      'doubtful matters',
      'shubuhat',
      'الحلال بين',
      'bukhari 52',
      'nawawi 6',
    ],
  };

  /// Expands an input query with high-confidence Islamic concept synonyms
  static Set<String> expandKeywords(String query) {
    final lower = query.toLowerCase().trim();
    final Set<String> expanded = {};

    for (final cluster in _conceptClusters.values) {
      final matchesCluster = cluster.any((term) => lower.contains(term));
      if (matchesCluster) {
        expanded.addAll(cluster); // Add full alias cluster
      }
    }

    return expanded;
  }

  /// Identifies the canonical cluster key if the query relates to a primary Islamic concept
  static String? identifyConcept(String query) {
    final lower = query.toLowerCase().trim();
    for (final entry in _conceptClusters.entries) {
      if (entry.value.any((term) => lower.contains(term))) {
        return entry.key;
      }
    }
    return null;
  }
}
