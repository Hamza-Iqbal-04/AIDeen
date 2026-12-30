import '../models/prayer_times.dart';

class DailySunnahTemplate {
  final String id;
  final String title;
  final String subtitle;
  final bool hasAdhkarSheet;

  const DailySunnahTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    this.hasAdhkarSheet = false,
  });
}

class AdhkarCatalog {
  AdhkarCatalog._();

  static const List<AdhkarPhrase> _morningPool = [
    AdhkarPhrase(
      id: 'morning_kursi',
      title: 'Ayat al-Kursi',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
      transliteration:
          'Allahu la ilaha illa Huwa, Al-Hayyul-Qayyum. La ta\'khudhuhu sinatun wa la nawm...',
      translation:
          'Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep.',
      reference: 'Quran 2:255 (An-Nasa\'i, Al-Kubra #9928)',
      targetCount: 1,
    ),
    AdhkarPhrase(
      id: 'morning_asbahna',
      title: 'Morning Affirmation of Sovereignty',
      arabic:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      transliteration:
          'Asbahna wa asbahal-mulku lillahi wal-hamdu lillahi la ilaha illAllahu wahdahu la sharika lah.',
      translation:
          'We have reached the morning and with it all dominion belongs to Allah, and all praise belongs to Allah. None has the right to be worshipped except Allah alone.',
      reference: 'Sahih Muslim #2723',
      targetCount: 1,
    ),
    AdhkarPhrase(
      id: 'morning_bismillah',
      title: 'Protection in Allah\'s Name',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      transliteration:
          'Bismillahilladhi la yadurru ma\'as-mihi shay\'un fil-ardi wa la fis-sama\'i wa Huwas-Sami\'ul-\'Alim.',
      translation:
          'In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, All-Knowing.',
      reference: 'Sunan Abi Dawud #5088',
      targetCount: 3,
    ),
    AdhkarPhrase(
      id: 'morning_raditu',
      title: 'Contentment with Allah as Lord',
      arabic:
          'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
      transliteration:
          'Raditu billahi Rabban wa bil-Islami dinan wa bi-Muhammadin (sallAllahu \'alayhi wa sallam) nabiyya.',
      translation:
          'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad as my Prophet.',
      reference: 'Sunan Abi Dawud #5072',
      targetCount: 3,
    ),
    AdhkarPhrase(
      id: 'morning_hasbi',
      title: 'Reliance Upon Allah',
      arabic:
          'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ۖ عَلَيْهِ تَوَكَّلْتُ ۖ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      transliteration:
          'Hasbiyallahu la ilaha illa Huwa, \'alayhi tawakkaltu wa Huwa Rabbul-\'Arshil-\'Azim.',
      translation:
          'Sufficient for me is Allah; there is no deity except Him. Upon Him I rely, and He is the Lord of the Mighty Throne.',
      reference: 'Quran 9:129 (Sunan Abi Dawud #5081)',
      targetCount: 7,
    ),
    AdhkarPhrase(
      id: 'morning_ilm',
      title: 'Asking for Beneficial Knowledge',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
      transliteration:
          'Allahumma inni as\'aluka \'ilman nafi\'an wa rizqan tayyiban wa \'amalan mutaqabbala.',
      translation:
          'O Allah, indeed I ask You for beneficial knowledge, goodly provision, and accepted deeds.',
      reference: 'Sunan Ibn Majah #925',
      targetCount: 1,
    ),
    AdhkarPhrase(
      id: 'morning_tasbih',
      title: 'SubhanAllahi wa bihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      transliteration: 'SubhanAllahi wa bihamdihi.',
      translation: 'Glory and praise be to Allah.',
      reference: 'Sahih Muslim #2692',
      targetCount: 33,
    ),
  ];

  static const List<AdhkarPhrase> _eveningPool = [
    AdhkarPhrase(
      id: 'evening_amsayna',
      title: 'Evening Affirmation',
      arabic:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      transliteration:
          'Amsayna wa amsal-mulku lillahi wal-hamdu lillahi la ilaha illAllahu wahdahu la sharika lah.',
      translation:
          'We have reached the evening and with it all sovereignty belongs to Allah, and all praise belongs to Allah. None has the right to be worshipped except Allah alone.',
      reference: 'Sahih Muslim #2723',
      targetCount: 1,
    ),
    AdhkarPhrase(
      id: 'evening_istighfar',
      title: 'Sayyidul Istighfar',
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ',
      transliteration:
          'Allahumma Anta Rabbi la ilaha illa Anta, khalaqtani wa ana \'abduka...',
      translation:
          'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant.',
      reference: 'Sahih al-Bukhari #6306',
      targetCount: 1,
    ),
    AdhkarPhrase(
      id: 'evening_refuge',
      title: 'Seeking Evening Refuge',
      arabic:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration:
          'A\'udhu bikalimatillahit-tammati min sharri ma khalaq.',
      translation:
          'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      reference: 'Sahih Muslim #2709',
      targetCount: 3,
    ),
    AdhkarPhrase(
      id: 'evening_hayyu',
      title: 'Seeking Help in Allah\'s Mercy',
      arabic:
          'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ',
      transliteration:
          'Ya Hayyu ya Qayyum birahmatika astaghith, aslih li sha\'ni kullah.',
      translation:
          'O Ever-Living, O Sustainer, in Your mercy I seek relief; rectify all of my affairs for me.',
      reference: 'Sunan an-Nasa\'i al-Kubra #10405',
      targetCount: 1,
    ),
    AdhkarPhrase(
      id: 'evening_muawwidhat',
      title: 'Surah Al-Ikhlas (Protection)',
      arabic:
          'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      transliteration:
          'Qul HuwAllahu Ahad. Allahus-Samad. Lam yalid wa lam yulad. Wa lam yakun lahu kufuwan ahad.',
      translation:
          'Say, He is Allah, [who is] One, Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent.',
      reference: 'Quran 112:1-4 (Sunan Abi Dawud #5082)',
      targetCount: 3,
    ),
    AdhkarPhrase(
      id: 'evening_tahlil',
      title: 'Daily Istighfar',
      arabic: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
      transliteration: 'Astaghfirullaha wa atubu ilayh.',
      translation: 'I seek Allah\'s forgiveness and turn to Him in repentance.',
      reference: 'Sahih al-Bukhari #6307',
      targetCount: 33,
    ),
  ];

  static const List<AdhkarPhrase> postPrayerTasbih = [
    AdhkarPhrase(
      id: 'tasbih_subhanallah',
      title: 'SubhanAllah',
      arabic: 'سُبْحَانَ اللَّهِ',
      transliteration: 'SubhanAllah',
      translation: 'Glory be to Allah.',
      reference: 'Sahih Muslim #597',
      targetCount: 33,
    ),
    AdhkarPhrase(
      id: 'tasbih_alhamdulillah',
      title: 'Alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّهِ',
      transliteration: 'Alhamdulillah',
      translation: 'All praise is due to Allah.',
      reference: 'Sahih Muslim #597',
      targetCount: 33,
    ),
    AdhkarPhrase(
      id: 'tasbih_allahuakbar',
      title: 'Allahu Akbar',
      arabic: 'اللَّهُ أَكْبَرُ',
      transliteration: 'Allahu Akbar',
      translation: 'Allah is the Greatest.',
      reference: 'Sahih Muslim #597',
      targetCount: 34,
    ),
  ];

  static const List<AdhkarPhrase> salawatCollection = [
    AdhkarPhrase(
      id: 'salawat_short',
      title: 'Friday Salawat upon the Prophet',
      arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ',
      transliteration: 'Allahumma salli \'ala Muhammadin wa \'ala ali Muhammad.',
      translation:
          'O Allah, send prayers upon Muhammad and upon the family of Muhammad.',
      reference: 'Sunan Abi Dawud #1047 · Sahih al-Bukhari #3370',
      targetCount: 33,
    ),
    AdhkarPhrase(
      id: 'salawat_ibrahimiyyah',
      title: 'As-Salat al-Ibrahimiyyah',
      arabic:
          'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
      transliteration:
          'Allahumma salli \'ala Muhammadin wa \'ala ali Muhammadin kama sallayta \'ala Ibrahima wa \'ala ali Ibrahima innaka Hamidun Majid.',
      translation:
          'O Allah, send grace and honor upon Muhammad and his family as You did upon Ibrahim and his family. Truly You are Praiseworthy and Glorious.',
      reference: 'Sahih al-Bukhari #3370',
      targetCount: 10,
    ),
  ];

  static const List<AdhkarPhrase> istighfar100Collection = [
    AdhkarPhrase(
      id: 'daily_istighfar_100',
      title: '100x Prophetic Istighfar',
      arabic: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
      transliteration: 'Astaghfirullaha wa atubu ilayh.',
      translation: 'I seek Allah\'s forgiveness and turn to Him in repentance.',
      reference: 'Sahih Muslim #2702',
      targetCount: 100,
    ),
    AdhkarPhrase(
      id: 'daily_tahlil_100',
      title: 'SubhanAllahi wa bihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      transliteration: 'SubhanAllahi wa bihamdihi.',
      translation: 'Glory and praise be to Allah.',
      reference: 'Sahih al-Bukhari #6405',
      targetCount: 100,
    ),
  ];

  static const List<DailySunnahTemplate> _rotatingMiddleSunnahs = [
    DailySunnahTemplate(
      id: 'duha',
      title: 'Salat ad-Duha (Forenoon)',
      subtitle: '2 to 8 rak\'ahs after sunrise · Sahih Muslim #720',
    ),
    DailySunnahTemplate(
      id: 'rawatib_12',
      title: '12 Sunnah Rawatib Prayers',
      subtitle: 'Voluntary prayers before/after Fard · Sahih Muslim #728',
    ),
    DailySunnahTemplate(
      id: 'wudu_prayer',
      title: 'Two Rak\'ahs After Wudu',
      subtitle: 'Sunnah prayer with focus · Sahih al-Bukhari #1149',
    ),
    DailySunnahTemplate(
      id: 'sadaqah_word',
      title: 'Daily Charity or Kind Word',
      subtitle: 'A kind word is charity · Sahih al-Bukhari #2989',
    ),
  ];

  static const List<DailySunnahTemplate> _rotatingNightSunnahs = [
    DailySunnahTemplate(
      id: 'witr',
      title: 'Salat al-Witr & Tasbih',
      subtitle: 'Odd night prayer & 33x Tasbih · Sahih Muslim #597',
      hasAdhkarSheet: true,
    ),
    DailySunnahTemplate(
      id: 'surah_mulk',
      title: 'Recite Surah Al-Mulk (Night)',
      subtitle: '30 verses before sleep · Jami\' at-Tirmidhi #2892',
    ),
    DailySunnahTemplate(
      id: 'istighfar_100',
      title: '100x Istighfar & Praise',
      subtitle: 'Seeking forgiveness daily · Sahih Muslim #2702',
      hasAdhkarSheet: true,
    ),
  ];

  static int _dayOfYear(DateTime date) =>
      date.difference(DateTime(date.year, 1, 1)).inDays + 1;

  /// Returns a date-aware set of 4 Sunnah & Adhkar practices that adapt by weekday and rotate daily.
  static List<DailySunnahTemplate> dailySunnahTemplatesForDate(DateTime date) {
    final daySeed = _dayOfYear(date);

    const morning = DailySunnahTemplate(
      id: 'adhkar_morning',
      title: 'Morning Adhkar',
      subtitle: 'Daily rotating Fajr remembrance',
      hasAdhkarSheet: true,
    );
    const evening = DailySunnahTemplate(
      id: 'adhkar_evening',
      title: 'Evening Adhkar',
      subtitle: 'Daily rotating Maghrib remembrance',
      hasAdhkarSheet: true,
    );

    if (date.weekday == DateTime.friday) {
      return const [
        morning,
        DailySunnahTemplate(
          id: 'friday_kahf',
          title: 'Recite Surah Al-Kahf (Jumu\'ah)',
          subtitle: 'Friday illumination · Al-Mustadrak #3392',
        ),
        evening,
        DailySunnahTemplate(
          id: 'friday_salawat',
          title: 'Abundant Friday Salawat',
          subtitle: 'Send prayers upon the Prophet · Sunan Abi Dawud #1047',
          hasAdhkarSheet: true,
        ),
      ];
    }

    if (date.weekday == DateTime.monday || date.weekday == DateTime.thursday) {
      return [
        morning,
        const DailySunnahTemplate(
          id: 'mon_thu_fast_dua',
          title: 'Monday & Thursday Sunnah',
          subtitle: 'Voluntary fast or extra dua · Jami\' at-Tirmidhi #747',
        ),
        evening,
        _rotatingNightSunnahs[daySeed % _rotatingNightSunnahs.length],
      ];
    }

    final middle =
        _rotatingMiddleSunnahs[daySeed % _rotatingMiddleSunnahs.length];
    final night =
        _rotatingNightSunnahs[(daySeed + 1) % _rotatingNightSunnahs.length];

    return [
      morning,
      middle,
      evening,
      night,
    ];
  }

  static List<AdhkarPhrase> get morningAdhkar => _morningPool.take(4).toList();
  static List<AdhkarPhrase> get eveningAdhkar => _eveningPool.take(4).toList();

  /// Returns rotated authentic phrases for the given calendar [date] and Sunnah ID.
  static List<AdhkarPhrase> phrasesForSunnah(
    String sunnahId, {
    DateTime? date,
  }) {
    final targetDate = date ?? DateTime.now();
    final daySeed = _dayOfYear(targetDate);

    switch (sunnahId) {
      case 'adhkar_morning':
        return _selectRotated(_morningPool, daySeed, count: 4);
      case 'adhkar_evening':
        return _selectRotated(_eveningPool, daySeed, count: 4);
      case 'friday_salawat':
        return salawatCollection;
      case 'istighfar_100':
        return istighfar100Collection;
      default:
        return postPrayerTasbih;
    }
  }

  static List<AdhkarPhrase> _selectRotated(
    List<AdhkarPhrase> pool,
    int daySeed, {
    required int count,
  }) {
    if (pool.length <= count) return pool;
    final List<AdhkarPhrase> result = [pool.first];
    final rest = pool.sublist(1);
    final offset = daySeed % rest.length;
    for (int i = 0; i < count - 1; i++) {
      result.add(rest[(offset + i) % rest.length]);
    }
    return result;
  }
}
