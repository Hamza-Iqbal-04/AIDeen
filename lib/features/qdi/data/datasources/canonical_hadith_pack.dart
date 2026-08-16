class HadithCollectionSeedData {
  final String id;
  final String nameArabic;
  final String nameEnglish;
  final int totalHadiths;

  const HadithCollectionSeedData({
    required this.id,
    required this.nameArabic,
    required this.nameEnglish,
    required this.totalHadiths,
  });
}

class HadithBookSeedData {
  final int id;
  final String collectionId;
  final int bookNumber;
  final String nameArabic;
  final String nameEnglish;

  const HadithBookSeedData({
    required this.id,
    required this.collectionId,
    required this.bookNumber,
    required this.nameArabic,
    required this.nameEnglish,
  });
}

class HadithSeedData {
  final String collectionId;
  final int bookId;
  final String hadithNumber;
  final String textArabic;
  final String textEnglish;
  final String grade;
  final String? narrator;

  const HadithSeedData({
    required this.collectionId,
    required this.bookId,
    required this.hadithNumber,
    required this.textArabic,
    required this.textEnglish,
    required this.grade,
    this.narrator,
  });
}

class CanonicalHadithPack {
  static const List<HadithCollectionSeedData> collections = [
    HadithCollectionSeedData(
      id: 'nawawi40',
      nameArabic: 'الأربعون النووية',
      nameEnglish: 'An-Nawawi\'s 40 Hadith',
      totalHadiths: 42,
    ),
    HadithCollectionSeedData(
      id: 'bukhari',
      nameArabic: 'صحيح البخاري',
      nameEnglish: 'Sahih al-Bukhari',
      totalHadiths: 7563,
    ),
    HadithCollectionSeedData(
      id: 'muslim',
      nameArabic: 'صحيح مسلم',
      nameEnglish: 'Sahih Muslim',
      totalHadiths: 7500,
    ),
  ];

  static const List<HadithBookSeedData> books = [
    HadithBookSeedData(id: 1, collectionId: 'nawawi40', bookNumber: 1, nameArabic: 'الأربعون النووية', nameEnglish: '40 Hadith of Imam an-Nawawi'),
    HadithBookSeedData(id: 2, collectionId: 'bukhari', bookNumber: 1, nameArabic: 'بدء الوحي', nameEnglish: 'Revelation'),
    HadithBookSeedData(id: 3, collectionId: 'bukhari', bookNumber: 2, nameArabic: 'كتاب الإيمان', nameEnglish: 'Belief'),
    HadithBookSeedData(id: 78, collectionId: 'bukhari', bookNumber: 78, nameArabic: 'كتاب الأدب', nameEnglish: 'Good Manners'),
    HadithBookSeedData(id: 81, collectionId: 'bukhari', bookNumber: 81, nameArabic: 'كتاب الرقاق', nameEnglish: 'Heart-melting Traditions'),
    HadithBookSeedData(id: 100, collectionId: 'muslim', bookNumber: 1, nameArabic: 'كتاب الإيمان', nameEnglish: 'The Book of Faith'),
  ];

  /// Core authentic Hadiths foundational to Islamic creed, worship, and jurisprudence
  static const List<HadithSeedData> coreHadiths = [
    // --- Hadith 1: Intentions (Niyyah) ---
    HadithSeedData(
      collectionId: 'bukhari',
      bookId: 2,
      hadithNumber: '1',
      narrator: 'Umar ibn al-Khattab',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى، فَمَنْ كَانَتْ هِجْرَتُهُ إِلَى دُنْيَا يُصِيبُهَا أَوْ إِلَى امْرَأَةٍ يَنْكِحُهَا فَهِجْرَتُهُ إِلَى مَا هَاجَرَ إِلَيْهِ.',
      textEnglish: 'Actions are according to intentions, and everyone will get what was intended for. Whoever migrated for worldly gain or to marry a woman, his migration was for what he migrated to.',
    ),
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '1',
      narrator: 'Umar ibn al-Khattab',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى، فَمَنْ كَانَتْ هِجْرَتُهُ إِلَى دُنْيَا يُصِيبُهَا أَوْ إِلَى امْرَأَةٍ يَنْكِحُهَا فَهِجْرَتُهُ إِلَى مَا هَاجَرَ إِلَيْهِ.',
      textEnglish: 'Actions are according to intentions, and everyone will get what was intended for. Whoever migrated for worldly gain or to marry a woman, his migration was for what he migrated to.',
    ),

    // --- Hadith 2: Hadith of Jibril (Islam, Iman, Ihsan) ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '2',
      narrator: 'Umar ibn al-Khattab',
      grade: 'Sahih Muslim',
      textArabic: 'فَأَخْبِرْنِي عَنِ الإِسْلاَمِ قَالَ: الإِسْلاَمُ أَنْ تَشْهَدَ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَتُقِيمَ الصَّلاَةَ، وَتُؤْتِيَ الزَّكَاةَ، وَتَصُومَ رَمَضَانَ، وَتَحُجَّ الْبَيْتَ إِنِ اسْتَطَعْتَ إِلَيْهِ سَبِيلاً... قَالَ: فَأَخْبِرْنِي عَنِ الإِيمَانِ قَالَ: أَنْ تُؤْمِنَ بِاللَّهِ، وَمَلاَئِكَتِهِ، وَكُتُبِهِ، وَرُسُلِهِ، وَالْيَوْمِ الآخِرِ، وَتُؤْمِنَ بِالْقَدَرِ خَيْرِهِ وَشَرِّهِ... قَالَ: فَأَخْبِرْنِي عَنِ الإِحْسَانِ قَالَ: أَنْ تَعْبُدَ اللَّهَ كَأَنَّكَ تَرَاهُ فَإِنْ لَمْ تَكُنْ تَرَاهُ فَإِنَّهُ يَرَاكَ.',
      textEnglish: 'Islam is to testify that there is no god but Allah and Muhammad is the Messenger of Allah, establish prayer, give zakat, fast Ramadan, and perform pilgrimage to the House if you are able. Iman is to believe in Allah, His angels, His books, His messengers, the Last Day, and divine destiny, good and bad. Ihsan is to worship Allah as though you see Him, for if you do not see Him, He surely sees you.',
    ),

    // --- Hadith 3: Five Pillars of Islam ---
    HadithSeedData(
      collectionId: 'bukhari',
      bookId: 3,
      hadithNumber: '8',
      narrator: 'Abdullah ibn Umar',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلاَةِ، وَإِيتَاءِ الزَّكَاةِ، وَالْحَجِّ، وَصَوْمِ رَمَضَانَ.',
      textEnglish: 'Islam is built upon five [pillars]: testifying that there is no god but Allah and that Muhammad is the Messenger of Allah, establishing the prayer, paying zakat, pilgrimage to the House, and fasting Ramadan.',
    ),
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '3',
      narrator: 'Abdullah ibn Umar',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلاَةِ، وَإِيتَاءِ الزَّكَاةِ، وَالْحَجِّ، وَصَوْمِ رَمَضَانَ.',
      textEnglish: 'Islam is built upon five [pillars]: testifying that there is no god but Allah and that Muhammad is the Messenger of Allah, establishing the prayer, paying zakat, pilgrimage to the House, and fasting Ramadan.',
    ),

    // --- Hadith 5: Rejection of Innovations ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '5',
      narrator: 'Aisha',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'مَنْ أَحْدَثَ فِي أَمْرِنَا هَذَا مَا لَيْسَ فِيهِ فَهُوَ رَدٌّ.',
      textEnglish: 'Whoever innovates something in this matter of ours that is not from it, it is rejected.',
    ),

    // --- Hadith 6: Halal & Haram are Clear ---
    HadithSeedData(
      collectionId: 'bukhari',
      bookId: 3,
      hadithNumber: '52',
      narrator: 'An-Nu\'man ibn Bashir',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'إِنَّ الْحَلاَلَ بَيِّنٌ وَإِنَّ الْحَرَامَ بَيِّنٌ، وَبَيْنَهُمَا مُشْتَبِهَاتٌ لاَ يَعْلَمُهُنَّ كَثِيرٌ مِنَ النَّاسِ، فَمَنِ اتَّقَى الشُّبُهَاتِ اسْتَبْرَأَ لِدِينِهِ وَعِرْضِهِ... أَلاَ وَإِنَّ فِي الْجَسَدِ مُضْغَةً إِذَا صَلَحَتْ صَلَحَ الْجَسَدُ كُلُّهُ، وَإِذَا فَسَدَتْ فَسَدَ الْجَسَدُ كُلُّهُ، أَلاَ وَهِيَ الْقَلْبُ.',
      textEnglish: 'The lawful is clear and the unlawful is clear, and between them are doubtful matters about which many people do not know. Thus he who avoids doubtful matters clears himself in regard to his religion and his honor... Truly, in the body there is a morsel of flesh which, if it be whole, all the body is whole, and if it be diseased, all of it is diseased. Truly, it is the heart.',
    ),
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '6',
      narrator: 'An-Nu\'man ibn Bashir',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'إِنَّ الْحَلاَلَ بَيِّنٌ وَإِنَّ الْحَرَامَ بَيِّنٌ، وَبَيْنَهُمَا مُشْتَبِهَاتٌ لاَ يَعْلَمُهُنَّ كَثِيرٌ مِنَ النَّاسِ، فَمَنِ اتَّقَى الشُّبُهَاتِ اسْتَبْرَأَ لِدِينِهِ وَعِرْضِهِ... أَلاَ وَإِنَّ فِي الْجَسَدِ مُضْغَةً إِذَا صَلَحَتْ صَلَحَ الْجَسَدُ كُلُّهُ، وَإِذَا فَسَدَتْ فَسَدَ الْجَسَدُ كُلُّهُ، أَلاَ وَهِيَ الْقَلْبُ.',
      textEnglish: 'The lawful is clear and the unlawful is clear, and between them are doubtful matters about which many people do not know. Thus he who avoids doubtful matters clears himself in regard to his religion and his honor... Truly, in the body there is a morsel of flesh which, if it be whole, all the body is whole, and if it be diseased, all of it is diseased. Truly, it is the heart.',
    ),

    // --- Hadith 7: Religion is Sincerity (Naseehah) ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '7',
      narrator: 'Tamim ad-Dari',
      grade: 'Sahih Muslim',
      textArabic: 'الدِّينُ النَّصِيحَةُ، قُلْنَا: لِمَنْ؟ قَالَ: لِلَّهِ وَلِكِتَابِهِ وَلِرَسُولِهِ وَلأَئِمَّةِ الْمُسْلِمِينَ وَعَامَّتِهِمْ.',
      textEnglish: 'The religion is sincere advice. We said: To whom? He said: To Allah, His Book, His Messenger, and to the leaders of the Muslims and their common folk.',
    ),

    // --- Hadith 13: Loving for Brother what you Love for Yourself ---
    HadithSeedData(
      collectionId: 'bukhari',
      bookId: 3,
      hadithNumber: '13',
      narrator: 'Anas ibn Malik',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ.',
      textEnglish: 'None of you truly believes until he loves for his brother what he loves for himself.',
    ),
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '13',
      narrator: 'Anas ibn Malik',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ.',
      textEnglish: 'None of you truly believes until he loves for his brother what he loves for himself.',
    ),

    // --- Hadith 15: Speech, Neighbor & Guest ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '15',
      narrator: 'Abu Hurairah',
      grade: 'Sahih (Muttafaq Alayh)',
      textArabic: 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيُكْرِمْ جَارَهُ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيُكْرِمْ ضَيْفَهُ.',
      textEnglish: 'Whoever believes in Allah and the Last Day, let him speak good or remain silent. Whoever believes in Allah and the Last Day, let him honor his neighbor. And whoever believes in Allah and the Last Day, let him honor his guest.',
    ),

    // --- Hadith 16: Do Not Become Angry ---
    HadithSeedData(
      collectionId: 'bukhari',
      bookId: 78,
      hadithNumber: '6116',
      narrator: 'Abu Hurairah',
      grade: 'Sahih al-Bukhari',
      textArabic: 'أَنَّ رَجُلاً قَالَ لِلنَّبِيِّ صلى الله عليه وسلم: أَوْصِنِي. قَالَ: لاَ تَغْضَبْ. فَرَدَّدَ مِرَارًا، قَالَ: لاَ تَغْضَبْ.',
      textEnglish: 'A man said to the Prophet (ﷺ): Advise me. He said: Do not become angry. The man repeated his request several times, and he said: Do not become angry.',
    ),
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '16',
      narrator: 'Abu Hurairah',
      grade: 'Sahih al-Bukhari',
      textArabic: 'أَنَّ رَجُلاً قَالَ لِلنَّبِيِّ صلى الله عليه وسلم: أَوْصِنِي. قَالَ: لاَ تَغْضَبْ. فَرَدَّدَ مِرَارًا، قَالَ: لاَ تَغْضَبْ.',
      textEnglish: 'A man said to the Prophet (ﷺ): Advise me. He said: Do not become angry. The man repeated his request several times, and he said: Do not become angry.',
    ),

    // --- Hadith 18: Fear Allah wherever you are & Good Manners ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '18',
      narrator: 'Abu Dharr & Mu\'adh ibn Jabal',
      grade: 'Hasan (At-Tirmidhi)',
      textArabic: 'اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الْحَسَنَةَ تَمْحُهَا، وَخَالِقِ النَّاسَ بِخُلُقٍ حَسَنٍ.',
      textEnglish: 'Fear Allah wherever you may be, follow up an evil deed with a good one which will wipe it out, and treat people with good behavior.',
    ),

    // --- Hadith 23: Purity is Half of Faith ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '23',
      narrator: 'Abu Malik al-Ash\'ari',
      grade: 'Sahih Muslim',
      textArabic: 'الطُّهُورُ شَطْرُ الإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلأُ الْمِيزَانَ، وَسُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ تَمْلآنِ - أَوْ تَمْلأُ - مَا بَيْنَ السَّمَاوَاتِ وَالأَرْضِ، وَالصَّلاَةُ نُورٌ، وَالصَّدَقَةُ بُرْهَانٌ، وَالصَّبْرُ ضِيَاءٌ، وَالْقُرْآنُ حُجَّةٌ لَكَ أَوْ عَلَيْكَ، كُلُّ النَّاسِ يَغْدُو فَبَائِعٌ نَفْسَهُ فَمُعْتِقُهَا أَوْ مُوبِقُهَا.',
      textEnglish: 'Purity is half of faith. Alhamdulillah fills the scale, SubhanAllah and Alhamdulillah fill what is between heaven and earth. Prayer is light, charity is proof, patience is illumination, and the Quran is an argument for or against you.',
    ),

    // --- Hadith 32: No Harm and No Counter-Harm (La Darara wa la Dirar) ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '32',
      narrator: 'Abu Sa\'id al-Khudri',
      grade: 'Hasan (Ibn Majah & Malik)',
      textArabic: 'لاَ ضَرَرَ وَلاَ ضِرَارَ.',
      textEnglish: 'There shall be no infliction of harm, nor reciprocal retaliation of harm.',
    ),

    // --- Hadith 34: Changing Evil ---
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '34',
      narrator: 'Abu Sa\'id al-Khudri',
      grade: 'Sahih Muslim',
      textArabic: 'مَنْ رَأَى مِنْكُمْ مُنْكَرًا فَلْيُغَيِّرْهُ بِيَدِهِ، فَإِنْ لَمْ يَسْتَطِعْ فَبِلِسَانِهِ، فَإِنْ لَمْ يَسْتَطِعْ فَبِقَلْبِهِ، وَذَلِكَ أَضْعَفُ الإِيمَانِ.',
      textEnglish: 'Whosoever of you sees an evil, let him change it with his hand; and if he is not able to do so, then with his tongue; and if he is not able to do so, then with his heart — and that is the weakest of faith.',
    ),

    // --- Hadith 40: Be in this world as a stranger ---
    HadithSeedData(
      collectionId: 'bukhari',
      bookId: 81,
      hadithNumber: '6416',
      narrator: 'Abdullah ibn Umar',
      grade: 'Sahih al-Bukhari',
      textArabic: 'كُنْ فِي الدُّنْيَا كَأَنَّكَ غَرِيبٌ أَوْ عَابِرُ سَبِيلٍ.',
      textEnglish: 'Be in this world as if you were a stranger or a traveler along a path.',
    ),
    HadithSeedData(
      collectionId: 'nawawi40',
      bookId: 1,
      hadithNumber: '40',
      narrator: 'Abdullah ibn Umar',
      grade: 'Sahih al-Bukhari',
      textArabic: 'كُنْ فِي الدُّنْيَا كَأَنَّكَ غَرِيبٌ أَوْ عَابِرُ سَبِيلٍ.',
      textEnglish: 'Be in this world as if you were a stranger or a traveler along a path.',
    ),
  ];
}
