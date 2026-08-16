class SurahSeedData {
  final int id;
  final String nameArabic;
  final String nameEnglish;
  final String nameTranslated;
  final int versesCount;
  final String revelationPlace;

  const SurahSeedData({
    required this.id,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTranslated,
    required this.versesCount,
    required this.revelationPlace,
  });
}

class AyahSeedData {
  final int surahId;
  final int verseNumber;
  final String textArabic;
  final String textEnglish;
  final int juz;
  final int? page;

  const AyahSeedData({
    required this.surahId,
    required this.verseNumber,
    required this.textArabic,
    required this.textEnglish,
    required this.juz,
    this.page,
  });
}

class CanonicalQuranPack {
  /// All 114 Surahs of the Holy Quran
  static const List<SurahSeedData> surahs = [
    SurahSeedData(id: 1, nameArabic: 'الفاتحة', nameEnglish: 'Al-Fatihah', nameTranslated: 'The Opening', versesCount: 7, revelationPlace: 'makkah'),
    SurahSeedData(id: 2, nameArabic: 'البقرة', nameEnglish: 'Al-Baqarah', nameTranslated: 'The Cow', versesCount: 286, revelationPlace: 'madinah'),
    SurahSeedData(id: 3, nameArabic: 'آل عمران', nameEnglish: 'Ali Imran', nameTranslated: 'Family of Imran', versesCount: 200, revelationPlace: 'madinah'),
    SurahSeedData(id: 4, nameArabic: 'النساء', nameEnglish: 'An-Nisa', nameTranslated: 'The Women', versesCount: 176, revelationPlace: 'madinah'),
    SurahSeedData(id: 5, nameArabic: 'المائدة', nameEnglish: 'Al-Ma\'idah', nameTranslated: 'The Table Spread', versesCount: 120, revelationPlace: 'madinah'),
    SurahSeedData(id: 6, nameArabic: 'الأنعام', nameEnglish: 'Al-An\'am', nameTranslated: 'The Cattle', versesCount: 165, revelationPlace: 'makkah'),
    SurahSeedData(id: 7, nameArabic: 'الأعراف', nameEnglish: 'Al-A\'raf', nameTranslated: 'The Heights', versesCount: 206, revelationPlace: 'makkah'),
    SurahSeedData(id: 8, nameArabic: 'الأنفال', nameEnglish: 'Al-Anfal', nameTranslated: 'The Spoils of War', versesCount: 75, revelationPlace: 'madinah'),
    SurahSeedData(id: 9, nameArabic: 'التوبة', nameEnglish: 'At-Tawbah', nameTranslated: 'The Repentance', versesCount: 129, revelationPlace: 'madinah'),
    SurahSeedData(id: 10, nameArabic: 'يونس', nameEnglish: 'Yunus', nameTranslated: 'Jonah', versesCount: 109, revelationPlace: 'makkah'),
    SurahSeedData(id: 11, nameArabic: 'هود', nameEnglish: 'Hud', nameTranslated: 'Hud', versesCount: 123, revelationPlace: 'makkah'),
    SurahSeedData(id: 12, nameArabic: 'يوسف', nameEnglish: 'Yusuf', nameTranslated: 'Joseph', versesCount: 111, revelationPlace: 'makkah'),
    SurahSeedData(id: 13, nameArabic: 'الرعد', nameEnglish: 'Ar-Ra\'d', nameTranslated: 'The Thunder', versesCount: 43, revelationPlace: 'madinah'),
    SurahSeedData(id: 14, nameArabic: 'إبراهيم', nameEnglish: 'Ibrahim', nameTranslated: 'Abraham', versesCount: 52, revelationPlace: 'makkah'),
    SurahSeedData(id: 15, nameArabic: 'الحجر', nameEnglish: 'Al-Hijr', nameTranslated: 'The Rocky Tract', versesCount: 99, revelationPlace: 'makkah'),
    SurahSeedData(id: 16, nameArabic: 'النحل', nameEnglish: 'An-Nahl', nameTranslated: 'The Bee', versesCount: 128, revelationPlace: 'makkah'),
    SurahSeedData(id: 17, nameArabic: 'الإسراء', nameEnglish: 'Al-Isra', nameTranslated: 'The Night Journey', versesCount: 111, revelationPlace: 'makkah'),
    SurahSeedData(id: 18, nameArabic: 'الكهف', nameEnglish: 'Al-Kahf', nameTranslated: 'The Cave', versesCount: 110, revelationPlace: 'makkah'),
    SurahSeedData(id: 19, nameArabic: 'مريم', nameEnglish: 'Maryam', nameTranslated: 'Mary', versesCount: 98, revelationPlace: 'makkah'),
    SurahSeedData(id: 20, nameArabic: 'طه', nameEnglish: 'Ta-Ha', nameTranslated: 'Ta-Ha', versesCount: 135, revelationPlace: 'makkah'),
    SurahSeedData(id: 21, nameArabic: 'الأنبياء', nameEnglish: 'Al-Anbiya', nameTranslated: 'The Prophets', versesCount: 112, revelationPlace: 'makkah'),
    SurahSeedData(id: 22, nameArabic: 'الحج', nameEnglish: 'Al-Hajj', nameTranslated: 'The Pilgrimage', versesCount: 78, revelationPlace: 'madinah'),
    SurahSeedData(id: 23, nameArabic: 'المؤمنون', nameEnglish: 'Al-Mu\'minun', nameTranslated: 'The Believers', versesCount: 118, revelationPlace: 'makkah'),
    SurahSeedData(id: 24, nameArabic: 'النور', nameEnglish: 'An-Nur', nameTranslated: 'The Light', versesCount: 64, revelationPlace: 'madinah'),
    SurahSeedData(id: 25, nameArabic: 'الفرقان', nameEnglish: 'Al-Furqan', nameTranslated: 'The Criterion', versesCount: 77, revelationPlace: 'makkah'),
    SurahSeedData(id: 26, nameArabic: 'الشعراء', nameEnglish: 'Ash-Shu\'ara', nameTranslated: 'The Poets', versesCount: 227, revelationPlace: 'makkah'),
    SurahSeedData(id: 27, nameArabic: 'النمل', nameEnglish: 'An-Naml', nameTranslated: 'The Ant', versesCount: 93, revelationPlace: 'makkah'),
    SurahSeedData(id: 28, nameArabic: 'القصص', nameEnglish: 'Al-Qasas', nameTranslated: 'The Stories', versesCount: 88, revelationPlace: 'makkah'),
    SurahSeedData(id: 29, nameArabic: 'العنكبوت', nameEnglish: 'Al-\'Ankabut', nameTranslated: 'The Spider', versesCount: 69, revelationPlace: 'makkah'),
    SurahSeedData(id: 30, nameArabic: 'الروم', nameEnglish: 'Ar-Rum', nameTranslated: 'The Romans', versesCount: 60, revelationPlace: 'makkah'),
    SurahSeedData(id: 31, nameArabic: 'لقمان', nameEnglish: 'Luqman', nameTranslated: 'Luqman', versesCount: 34, revelationPlace: 'makkah'),
    SurahSeedData(id: 32, nameArabic: 'السجدة', nameEnglish: 'As-Sajdah', nameTranslated: 'The Prostration', versesCount: 30, revelationPlace: 'makkah'),
    SurahSeedData(id: 33, nameArabic: 'الأحزاب', nameEnglish: 'Al-Ahzab', nameTranslated: 'The Combined Forces', versesCount: 73, revelationPlace: 'madinah'),
    SurahSeedData(id: 34, nameArabic: 'سبأ', nameEnglish: 'Saba', nameTranslated: 'Sheba', versesCount: 54, revelationPlace: 'makkah'),
    SurahSeedData(id: 35, nameArabic: 'فاطر', nameEnglish: 'Fatir', nameTranslated: 'Originator', versesCount: 45, revelationPlace: 'makkah'),
    SurahSeedData(id: 36, nameArabic: 'يس', nameEnglish: 'Ya-Sin', nameTranslated: 'Ya-Sin', versesCount: 83, revelationPlace: 'makkah'),
    SurahSeedData(id: 37, nameArabic: 'الصافات', nameEnglish: 'As-Saffat', nameTranslated: 'Those who set the Ranks', versesCount: 182, revelationPlace: 'makkah'),
    SurahSeedData(id: 38, nameArabic: 'ص', nameEnglish: 'Sad', nameTranslated: 'The Letter "Saad"', versesCount: 88, revelationPlace: 'makkah'),
    SurahSeedData(id: 39, nameArabic: 'الزمر', nameEnglish: 'Az-Zumar', nameTranslated: 'The Troops', versesCount: 75, revelationPlace: 'makkah'),
    SurahSeedData(id: 40, nameArabic: 'غافر', nameEnglish: 'Ghafir', nameTranslated: 'The Forgiver', versesCount: 85, revelationPlace: 'makkah'),
    SurahSeedData(id: 41, nameArabic: 'فصلت', nameEnglish: 'Fussilat', nameTranslated: 'Explained in Detail', versesCount: 54, revelationPlace: 'makkah'),
    SurahSeedData(id: 42, nameArabic: 'الشورى', nameEnglish: 'Ash-Shura', nameTranslated: 'The Consultation', versesCount: 53, revelationPlace: 'makkah'),
    SurahSeedData(id: 43, nameArabic: 'الزخرف', nameEnglish: 'Az-Zukhruf', nameTranslated: 'The Ornaments of Gold', versesCount: 89, revelationPlace: 'makkah'),
    SurahSeedData(id: 44, nameArabic: 'الدخان', nameEnglish: 'Ad-Dukhan', nameTranslated: 'The Smoke', versesCount: 59, revelationPlace: 'makkah'),
    SurahSeedData(id: 45, nameArabic: 'الجاثية', nameEnglish: 'Al-Jathiyah', nameTranslated: 'The Crouching', versesCount: 37, revelationPlace: 'makkah'),
    SurahSeedData(id: 46, nameArabic: 'الأحقاف', nameEnglish: 'Al-Ahqaf', nameTranslated: 'The Wind-Curved Sandhills', versesCount: 35, revelationPlace: 'makkah'),
    SurahSeedData(id: 47, nameArabic: 'محمد', nameEnglish: 'Muhammad', nameTranslated: 'Muhammad', versesCount: 38, revelationPlace: 'madinah'),
    SurahSeedData(id: 48, nameArabic: 'الفتح', nameEnglish: 'Al-Fath', nameTranslated: 'The Victory', versesCount: 29, revelationPlace: 'madinah'),
    SurahSeedData(id: 49, nameArabic: 'الحجرات', nameEnglish: 'Al-Hujurat', nameTranslated: 'The Rooms', versesCount: 18, revelationPlace: 'madinah'),
    SurahSeedData(id: 50, nameArabic: 'ق', nameEnglish: 'Qaf', nameTranslated: 'The Letter "Qaf"', versesCount: 45, revelationPlace: 'makkah'),
    SurahSeedData(id: 51, nameArabic: 'الذاريات', nameEnglish: 'Adh-Dhariyat', nameTranslated: 'The Winnowing Winds', versesCount: 60, revelationPlace: 'makkah'),
    SurahSeedData(id: 52, nameArabic: 'الطور', nameEnglish: 'At-Tur', nameTranslated: 'The Mount', versesCount: 49, revelationPlace: 'makkah'),
    SurahSeedData(id: 53, nameArabic: 'النجم', nameEnglish: 'An-Najm', nameTranslated: 'The Star', versesCount: 62, revelationPlace: 'makkah'),
    SurahSeedData(id: 54, nameArabic: 'القمر', nameEnglish: 'Al-Qamar', nameTranslated: 'The Moon', versesCount: 55, revelationPlace: 'makkah'),
    SurahSeedData(id: 55, nameArabic: 'الرحمن', nameEnglish: 'Ar-Rahman', nameTranslated: 'The Beneficent', versesCount: 78, revelationPlace: 'madinah'),
    SurahSeedData(id: 56, nameArabic: 'الواقعة', nameEnglish: 'Al-Waqi\'ah', nameTranslated: 'The Inevitable', versesCount: 96, revelationPlace: 'makkah'),
    SurahSeedData(id: 57, nameArabic: 'الحديد', nameEnglish: 'Al-Hadid', nameTranslated: 'The Iron', versesCount: 29, revelationPlace: 'madinah'),
    SurahSeedData(id: 58, nameArabic: 'المجادلة', nameEnglish: 'Al-Mujadila', nameTranslated: 'The Pleading Woman', versesCount: 22, revelationPlace: 'madinah'),
    SurahSeedData(id: 59, nameArabic: 'الحشر', nameEnglish: 'Al-Hashr', nameTranslated: 'The Exile', versesCount: 24, revelationPlace: 'madinah'),
    SurahSeedData(id: 60, nameArabic: 'الممتحنة', nameEnglish: 'Al-Mumtahanah', nameTranslated: 'She that is to be examined', versesCount: 13, revelationPlace: 'madinah'),
    SurahSeedData(id: 61, nameArabic: 'الصف', nameEnglish: 'As-Saff', nameTranslated: 'The Ranks', versesCount: 14, revelationPlace: 'madinah'),
    SurahSeedData(id: 62, nameArabic: 'الجمعة', nameEnglish: 'Al-Jumu\'ah', nameTranslated: 'The Congregation, Friday', versesCount: 11, revelationPlace: 'madinah'),
    SurahSeedData(id: 63, nameArabic: 'المنافقون', nameEnglish: 'Al-Munafiqun', nameTranslated: 'The Hypocrites', versesCount: 11, revelationPlace: 'madinah'),
    SurahSeedData(id: 64, nameArabic: 'التغابن', nameEnglish: 'At-Taghabun', nameTranslated: 'The Mutual Disillusion', versesCount: 18, revelationPlace: 'madinah'),
    SurahSeedData(id: 65, nameArabic: 'الطلاق', nameEnglish: 'At-Talaq', nameTranslated: 'The Divorce', versesCount: 12, revelationPlace: 'madinah'),
    SurahSeedData(id: 66, nameArabic: 'التحريم', nameEnglish: 'At-Tahrim', nameTranslated: 'The Prohibition', versesCount: 12, revelationPlace: 'madinah'),
    SurahSeedData(id: 67, nameArabic: 'الملك', nameEnglish: 'Al-Mulk', nameTranslated: 'The Sovereignty', versesCount: 30, revelationPlace: 'makkah'),
    SurahSeedData(id: 68, nameArabic: 'القلم', nameEnglish: 'Al-Qalam', nameTranslated: 'The Pen', versesCount: 52, revelationPlace: 'makkah'),
    SurahSeedData(id: 69, nameArabic: 'الحاقة', nameEnglish: 'Al-Haqqah', nameTranslated: 'The Reality', versesCount: 52, revelationPlace: 'makkah'),
    SurahSeedData(id: 70, nameArabic: 'المعارج', nameEnglish: 'Al-Ma\'arij', nameTranslated: 'The Ascending Stairways', versesCount: 44, revelationPlace: 'makkah'),
    SurahSeedData(id: 71, nameArabic: 'نوح', nameEnglish: 'Nuh', nameTranslated: 'Noah', versesCount: 28, revelationPlace: 'makkah'),
    SurahSeedData(id: 72, nameArabic: 'الجن', nameEnglish: 'Al-Jinn', nameTranslated: 'The Jinn', versesCount: 28, revelationPlace: 'makkah'),
    SurahSeedData(id: 73, nameArabic: 'المزمل', nameEnglish: 'Al-Muzzammil', nameTranslated: 'The Enshrouded One', versesCount: 20, revelationPlace: 'makkah'),
    SurahSeedData(id: 74, nameArabic: 'المدثر', nameEnglish: 'Al-Muddaththir', nameTranslated: 'The Cloaked One', versesCount: 56, revelationPlace: 'makkah'),
    SurahSeedData(id: 75, nameArabic: 'القيامة', nameEnglish: 'Al-Qiyamah', nameTranslated: 'The Resurrection', versesCount: 40, revelationPlace: 'makkah'),
    SurahSeedData(id: 76, nameArabic: 'الإنسان', nameEnglish: 'Al-Insan', nameTranslated: 'The Man', versesCount: 31, revelationPlace: 'madinah'),
    SurahSeedData(id: 77, nameArabic: 'المرسلات', nameEnglish: 'Al-Mursalat', nameTranslated: 'The Emissaries', versesCount: 50, revelationPlace: 'makkah'),
    SurahSeedData(id: 78, nameArabic: 'النبأ', nameEnglish: 'An-Naba', nameTranslated: 'The Tidings', versesCount: 40, revelationPlace: 'makkah'),
    SurahSeedData(id: 79, nameArabic: 'النازعات', nameEnglish: 'An-Nazi\'at', nameTranslated: 'Those who drag forth', versesCount: 46, revelationPlace: 'makkah'),
    SurahSeedData(id: 80, nameArabic: 'عبس', nameEnglish: '\'Abasa', nameTranslated: 'He Frowned', versesCount: 42, revelationPlace: 'makkah'),
    SurahSeedData(id: 81, nameArabic: 'التكوير', nameEnglish: 'At-Takwir', nameTranslated: 'The Overthrowing', versesCount: 29, revelationPlace: 'makkah'),
    SurahSeedData(id: 82, nameArabic: 'الانفطار', nameEnglish: 'Al-Infitar', nameTranslated: 'The Cleaving', versesCount: 19, revelationPlace: 'makkah'),
    SurahSeedData(id: 83, nameArabic: 'المطففين', nameEnglish: 'Al-Mutaffifin', nameTranslated: 'The Defrauding', versesCount: 36, revelationPlace: 'makkah'),
    SurahSeedData(id: 84, nameArabic: 'الانشقاق', nameEnglish: 'Al-Inshiqaq', nameTranslated: 'The Splitting Open', versesCount: 25, revelationPlace: 'makkah'),
    SurahSeedData(id: 85, nameArabic: 'البروج', nameEnglish: 'Al-Buruj', nameTranslated: 'The Mansions of the Stars', versesCount: 22, revelationPlace: 'makkah'),
    SurahSeedData(id: 86, nameArabic: 'الطارق', nameEnglish: 'At-Tariq', nameTranslated: 'The Morning Star', versesCount: 17, revelationPlace: 'makkah'),
    SurahSeedData(id: 87, nameArabic: 'الأعلى', nameEnglish: 'Al-A\'la', nameTranslated: 'The Most High', versesCount: 19, revelationPlace: 'makkah'),
    SurahSeedData(id: 88, nameArabic: 'الغاشية', nameEnglish: 'Al-Ghashiyah', nameTranslated: 'The Overwhelming', versesCount: 26, revelationPlace: 'makkah'),
    SurahSeedData(id: 89, nameArabic: 'الفجر', nameEnglish: 'Al-Fajr', nameTranslated: 'The Dawn', versesCount: 30, revelationPlace: 'makkah'),
    SurahSeedData(id: 90, nameArabic: 'البلد', nameEnglish: 'Al-Balad', nameTranslated: 'The City', versesCount: 20, revelationPlace: 'makkah'),
    SurahSeedData(id: 91, nameArabic: 'الشمس', nameEnglish: 'Ash-Shams', nameTranslated: 'The Sun', versesCount: 15, revelationPlace: 'makkah'),
    SurahSeedData(id: 92, nameArabic: 'الليل', nameEnglish: 'Al-Layl', nameTranslated: 'The Night', versesCount: 21, revelationPlace: 'makkah'),
    SurahSeedData(id: 93, nameArabic: 'الضحى', nameEnglish: 'Ad-Duha', nameTranslated: 'The Morning Hours', versesCount: 11, revelationPlace: 'makkah'),
    SurahSeedData(id: 94, nameArabic: 'الشرح', nameEnglish: 'Ash-Sharh', nameTranslated: 'The Relief', versesCount: 8, revelationPlace: 'makkah'),
    SurahSeedData(id: 95, nameArabic: 'التين', nameEnglish: 'At-Tin', nameTranslated: 'The Fig', versesCount: 8, revelationPlace: 'makkah'),
    SurahSeedData(id: 96, nameArabic: 'العلق', nameEnglish: 'Al-\'Alaq', nameTranslated: 'The Clot', versesCount: 19, revelationPlace: 'makkah'),
    SurahSeedData(id: 97, nameArabic: 'القدر', nameEnglish: 'Al-Qadr', nameTranslated: 'The Power, Fate', versesCount: 5, revelationPlace: 'makkah'),
    SurahSeedData(id: 98, nameArabic: 'البينة', nameEnglish: 'Al-Bayyinah', nameTranslated: 'The Clear Proof', versesCount: 8, revelationPlace: 'madinah'),
    SurahSeedData(id: 99, nameArabic: 'الزلزلة', nameEnglish: 'Az-Zalzalah', nameTranslated: 'The Earthquake', versesCount: 8, revelationPlace: 'madinah'),
    SurahSeedData(id: 100, nameArabic: 'العاديات', nameEnglish: 'Al-\'Adiyat', nameTranslated: 'The Courser', versesCount: 11, revelationPlace: 'makkah'),
    SurahSeedData(id: 101, nameArabic: 'القارعة', nameEnglish: 'Al-Qari\'ah', nameTranslated: 'The Calamity', versesCount: 11, revelationPlace: 'makkah'),
    SurahSeedData(id: 102, nameArabic: 'التكاثر', nameEnglish: 'At-Takathur', nameTranslated: 'The Rivalry in World Increase', versesCount: 8, revelationPlace: 'makkah'),
    SurahSeedData(id: 103, nameArabic: 'العصر', nameEnglish: 'Al-\'Asr', nameTranslated: 'The Declining Day, Epoch', versesCount: 3, revelationPlace: 'makkah'),
    SurahSeedData(id: 104, nameArabic: 'الهمزة', nameEnglish: 'Al-Humazah', nameTranslated: 'The Traducer', versesCount: 9, revelationPlace: 'makkah'),
    SurahSeedData(id: 105, nameArabic: 'الفيل', nameEnglish: 'Al-Fil', nameTranslated: 'The Elephant', versesCount: 5, revelationPlace: 'makkah'),
    SurahSeedData(id: 106, nameArabic: 'قريش', nameEnglish: 'Quraysh', nameTranslated: 'Quraysh', versesCount: 4, revelationPlace: 'makkah'),
    SurahSeedData(id: 107, nameArabic: 'الماعون', nameEnglish: 'Al-Ma\'un', nameTranslated: 'The Small Kindness', versesCount: 7, revelationPlace: 'makkah'),
    SurahSeedData(id: 108, nameArabic: 'الكوثر', nameEnglish: 'Al-Kawthar', nameTranslated: 'The Abundance', versesCount: 3, revelationPlace: 'makkah'),
    SurahSeedData(id: 109, nameArabic: 'الكافرون', nameEnglish: 'Al-Kafirun', nameTranslated: 'The Disbelievers', versesCount: 6, revelationPlace: 'makkah'),
    SurahSeedData(id: 110, nameArabic: 'النصر', nameEnglish: 'An-Nasr', nameTranslated: 'The Divine Support', versesCount: 3, revelationPlace: 'madinah'),
    SurahSeedData(id: 111, nameArabic: 'المسد', nameEnglish: 'Al-Masad', nameTranslated: 'The Palm Fiber', versesCount: 5, revelationPlace: 'makkah'),
    SurahSeedData(id: 112, nameArabic: 'الإخلاص', nameEnglish: 'Al-Ikhlas', nameTranslated: 'The Sincerity', versesCount: 4, revelationPlace: 'makkah'),
    SurahSeedData(id: 113, nameArabic: 'الفلق', nameEnglish: 'Al-Falaq', nameTranslated: 'The Daybreak', versesCount: 5, revelationPlace: 'makkah'),
    SurahSeedData(id: 114, nameArabic: 'الناس', nameEnglish: 'An-Nas', nameTranslated: 'Mankind', versesCount: 6, revelationPlace: 'makkah'),
  ];

  /// Canonical Core Ayahs with authentic classical Arabic and translations
  static const List<AyahSeedData> coreAyahs = [
    // --- Surah Al-Fatiha (1:1 - 1:7) ---
    AyahSeedData(surahId: 1, verseNumber: 1, textArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textEnglish: 'In the name of Allah, the Entirely Merciful, the Especially Merciful.', juz: 1, page: 1),
    AyahSeedData(surahId: 1, verseNumber: 2, textArabic: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', textEnglish: '[All] praise is [due] to Allah, Lord of the worlds -', juz: 1, page: 1),
    AyahSeedData(surahId: 1, verseNumber: 3, textArabic: 'الرَّحْمَٰنِ الرَّحِيمِ', textEnglish: 'The Entirely Merciful, the Especially Merciful,', juz: 1, page: 1),
    AyahSeedData(surahId: 1, verseNumber: 4, textArabic: 'مَالِكِ يَوْمِ الدِّينِ', textEnglish: 'Sovereign of the Day of Recompense.', juz: 1, page: 1),
    AyahSeedData(surahId: 1, verseNumber: 5, textArabic: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ', textEnglish: 'It is You we worship and You we ask for help.', juz: 1, page: 1),
    AyahSeedData(surahId: 1, verseNumber: 6, textArabic: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ', textEnglish: 'Guide us to the straight path -', juz: 1, page: 1),
    AyahSeedData(surahId: 1, verseNumber: 7, textArabic: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ', textEnglish: 'The path of those upon whom You have bestowed favor, not of those who have evoked [Your] anger or of those who are astray.', juz: 1, page: 1),

    // --- Surah Al-Baqarah: Ayat al-Kursi (2:255) ---
    AyahSeedData(
      surahId: 2,
      verseNumber: 255,
      textArabic: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      textEnglish: 'Allah - there is no deity except Him, the Ever-Living, the Sustainer of [all] existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. Who is it that can intercede with Him except by His permission? He knows what is [presently] before them and what will be after them, and they encompass not a thing of His knowledge except for what He wills. His Kursi (Throne) extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great.',
      juz: 3,
      page: 42,
    ),

    // --- Surah Al-Baqarah: Fasting (2:183) ---
    AyahSeedData(
      surahId: 2,
      verseNumber: 183,
      textArabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا كُتِبَ عَلَيْكُمُ الصِّيَامُ كَمَا كُتِبَ عَلَى الَّذِينَ مِنْ قَبْلِكُمْ لَعَلَّكُمْ تَتَّقُونَ',
      textEnglish: 'O you who have believed, decreed upon you is fasting as it was decreed upon those before you that you may become righteous.',
      juz: 2,
      page: 28,
    ),

    // --- Surah Al-Baqarah: Ramadan (2:185) ---
    AyahSeedData(
      surahId: 2,
      verseNumber: 185,
      textArabic: 'شَهْرُ رَمَضَانَ الَّذِي أُنْزِلَ فِيهِ الْقُرْآنُ هُدًى لِلنَّاسِ وَبَيِّنَاتٍ مِنَ الْهُدَىٰ وَالْفُرْقَانِ ۚ فَمَنْ شَهِدَ مِنْكُمُ الشَّهْرَ فَلْيَصُمْهُ',
      textEnglish: 'The month of Ramadan [is that] in which was revealed the Quran, a guidance for the people and clear proofs of guidance and criterion. So whoever sights [the new moon of] the month, let him fast it.',
      juz: 2,
      page: 28,
    ),

    // --- Surah Al-Baqarah: Amanar-Rasul (2:285 - 2:286) ---
    AyahSeedData(
      surahId: 2,
      verseNumber: 285,
      textArabic: 'آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ',
      textEnglish: 'The Messenger has believed in what was revealed to him from his Lord, and [so have] the believers. All of them have believed in Allah and His angels and His books and His messengers, [saying], "We make no distinction between any of His messengers." And they say, "We hear and we obey. [We seek] Your forgiveness, our Lord, and to You is the [final] destination."',
      juz: 3,
      page: 49,
    ),
    AyahSeedData(
      surahId: 2,
      verseNumber: 286,
      textArabic: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
      textEnglish: 'Allah does not charge a soul except [with that within] its capacity. It will have [the consequence of] what [good] it has gained, and it will bear [the consequence of] what [evil] it has earned. "Our Lord, do not impose blame upon us if we have forgotten or erred. Our Lord, and lay not upon us a burden like that which You laid upon those before us. Our Lord, and burden us not with that which we have no ability to bear. And pardon us; and forgive us; and have mercy upon us. You are our protector, so give us victory over the disbelieving people."',
      juz: 3,
      page: 49,
    ),

    // --- Surah An-Nisa: Justice (4:135) ---
    AyahSeedData(
      surahId: 4,
      verseNumber: 135,
      textArabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا كُونُوا قَوَّامِينَ بِالْقِسْطِ شُهَدَاءَ لِلَّهِ وَلَوْ عَلَىٰ أَنْفُسِكُمْ أَوِ الْوَالِدَيْنِ وَالْأَقْرَبِينَ',
      textEnglish: 'O you who have believed, be persistently standing firm in justice, witnesses for Allah, even if it be against yourselves or parents and relatives.',
      juz: 5,
      page: 100,
    ),

    // --- Surah Al-Ma'idah: Wudu & Taharah (5:6) ---
    AyahSeedData(
      surahId: 5,
      verseNumber: 6,
      textArabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا إِذَا قُمْتُمْ إِلَى الصَّلَاةِ فَاغْسِلُوا وُجُوهَكُمْ وَأَيْدِيَكُمْ إِلَى الْمَرَافِقِ وَامْسَحُوا بِرُءُوسِكُمْ وَأَرْجُلَكُمْ إِلَى الْكَعْبَيْنِ',
      textEnglish: 'O you who have believed, when you rise to perform prayer (wudu/ablution), wash your faces and your forearms to the elbows and wipe over your heads and wash your feet to the ankles.',
      juz: 6,
      page: 108,
    ),

    // --- Surah Al-Kahf: Opening Verses (18:1 - 18:4) ---
    AyahSeedData(
      surahId: 18,
      verseNumber: 1,
      textArabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَنْزَلَ عَلَىٰ عَبْدِهِ الْكِتَابَ وَلَمْ يَجْعَلْ لَهُ عِوَجًا',
      textEnglish: '[All] praise is [due] to Allah, who has sent down upon His Servant the Book and has not made therein any deviance.',
      juz: 15,
      page: 293,
    ),
    AyahSeedData(
      surahId: 18,
      verseNumber: 10,
      textArabic: 'إِذْ أَوَى الْفِتْيَةُ إِلَى الْكَهْفِ فَقَالُوا رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
      textEnglish: '[Mention] when the youths retreated to the cave and said, "Our Lord, grant us from Yourself mercy and prepare for us from our affair right guidance."',
      juz: 15,
      page: 294,
    ),

    // --- Surah Al-Nur: Light Verse (24:35) ---
    AyahSeedData(
      surahId: 24,
      verseNumber: 35,
      textArabic: 'اللَّهُ نُورُ السَّمَاوَاتِ وَالْأَرْضِ ۚ مَثَلُ نُورِهِ كَمِشْكَاةٍ فِيهَا مِصْبَاحٌ ۖ الْمِصْبَاحُ فِي زُجَاجَةٍ ۖ الزُّجَاجَةُ كَأَنَّهَا كَوْكَبٌ دُرِّيٌّ',
      textEnglish: 'Allah is the Light of the heavens and the earth. The example of His light is like a niche within which is a lamp, the lamp is within glass, the glass as if it were a pearly [white] star.',
      juz: 18,
      page: 354,
    ),

    // --- Surah Ya-Sin: Heart of Quran (36:82) ---
    AyahSeedData(
      surahId: 36,
      verseNumber: 82,
      textArabic: 'إِنَّمَا أَمْرُهُ إِذَا أَرَادَ شَيْئًا أَنْ يَقُولَ لَهُ كُنْ فَيَكُونُ',
      textEnglish: 'His command is only when He intends a thing that He says to it, "Be," and it is.',
      juz: 23,
      page: 445,
    ),

    // --- Surah Az-Zumar: Repentance (39:53) ---
    AyahSeedData(
      surahId: 39,
      verseNumber: 53,
      textArabic: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنْفُسِهِمْ لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا ۚ إِنَّهُ هُوَ الْغَفُورُ الرَّحِيمُ',
      textEnglish: 'Say, "O My servants who have transgressed against themselves [by sinning], do not despair of the mercy of Allah. Indeed, Allah forgives all sins. Indeed, it is He who is the Forgiving, the Merciful."',
      juz: 24,
      page: 464,
    ),

    // --- Surah Al-Hujurat: Brotherhood & Diversity (49:13) ---
    AyahSeedData(
      surahId: 49,
      verseNumber: 13,
      textArabic: 'يَا أَيُّهَا النَّاسُ إِنَّا خَلَقْنَاكُمْ مِنْ ذَكَرٍ وَأُنْثَىٰ وَجَعَلْنَاكُمْ شُعُوبًا وَقَبَائِلَ لِتَعَارَفُوا ۚ إِنَّ أَكْرَمَكُمْ عِنْدَ اللَّهِ أَتْقَاكُمْ',
      textEnglish: 'O mankind, indeed We have created you from male and female and made you peoples and tribes that you may know one another. Indeed, the most noble of you in the sight of Allah is the most righteous of you.',
      juz: 26,
      page: 517,
    ),

    // --- Surah Al-Mulk (67:1 - 67:2) ---
    AyahSeedData(
      surahId: 67,
      verseNumber: 1,
      textArabic: 'تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      textEnglish: 'Blessed is He in whose hand is dominion, and He is over all things competent -',
      juz: 29,
      page: 562,
    ),
    AyahSeedData(
      surahId: 67,
      verseNumber: 2,
      textArabic: 'الَّذِي خَلَقَ الْمَوْتَ وَالْحَيَاةَ لِيَبْلُوَكُمْ أَيُّكُمْ أَحْسَنُ عَمَلًا ۚ وَهُوَ الْعَزِيزُ الْغَفُورُ',
      textEnglish: '[He] who created death and life to test you [as to] which of you is best in deed - and He is the Exalted in Might, the Forgiving -',
      juz: 29,
      page: 562,
    ),

    // --- Surah Al-Qadr: Night of Decree (97:1 - 97:5) ---
    AyahSeedData(surahId: 97, verseNumber: 1, textArabic: 'إِنَّا أَنْزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ', textEnglish: 'Indeed, We sent the Quran down during the Night of Decree.', juz: 30, page: 598),
    AyahSeedData(surahId: 97, verseNumber: 2, textArabic: 'وَمَا أَدْرَاكَ مَا لَيْلَةُ الْقَدْرِ', textEnglish: 'And what can make you know what is the Night of Decree?', juz: 30, page: 598),
    AyahSeedData(surahId: 97, verseNumber: 3, textArabic: 'لَيْلَةُ الْقَدْرِ خَيْرٌ مِنْ أَلْفِ شَهْرٍ', textEnglish: 'The Night of Decree is better than a thousand months.', juz: 30, page: 598),
    AyahSeedData(surahId: 97, verseNumber: 4, textArabic: 'تَنَزَّلُ الْمَلَائِكَةُ وَالرُّوحُ فِيهَا بِإِذْنِ رَبِّهِمْ مِنْ كُلِّ أَمْرٍ', textEnglish: 'The angels and the Spirit descend therein by permission of their Lord for every matter.', juz: 30, page: 598),
    AyahSeedData(surahId: 97, verseNumber: 5, textArabic: 'سَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ', textEnglish: 'Peace it is until the emergence of dawn.', juz: 30, page: 598),

    // --- Surah Al-'Asr (103:1 - 103:3) ---
    AyahSeedData(surahId: 103, verseNumber: 1, textArabic: 'وَالْعَصْرِ', textEnglish: 'By time,', juz: 30, page: 601),
    AyahSeedData(surahId: 103, verseNumber: 2, textArabic: 'إِنَّ الْإِنْسَانَ لَفِي خُسْرٍ', textEnglish: 'Indeed, mankind is in loss,', juz: 30, page: 601),
    AyahSeedData(surahId: 103, verseNumber: 3, textArabic: 'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ', textEnglish: 'Except for those who have believed and done righteous deeds and advised each other to truth and advised each other to patience.', juz: 30, page: 601),

    // --- Surah Al-Ikhlas (112:1 - 112:4) ---
    AyahSeedData(surahId: 112, verseNumber: 1, textArabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ', textEnglish: 'Say, "He is Allah, [who is] One,', juz: 30, page: 604),
    AyahSeedData(surahId: 112, verseNumber: 2, textArabic: 'اللَّهُ الصَّمَدُ', textEnglish: 'Allah, the Eternal Refuge.', juz: 30, page: 604),
    AyahSeedData(surahId: 112, verseNumber: 3, textArabic: 'لَمْ يَلِدْ وَلَمْ يُولَدْ', textEnglish: 'He neither begets nor is born,', juz: 30, page: 604),
    AyahSeedData(surahId: 112, verseNumber: 4, textArabic: 'وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ', textEnglish: 'Nor is there to Him any equivalent."', juz: 30, page: 604),

    // --- Surah Al-Falaq (113:1 - 113:5) ---
    AyahSeedData(surahId: 113, verseNumber: 1, textArabic: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ', textEnglish: 'Say, "I seek refuge in the Lord of daybreak', juz: 30, page: 604),
    AyahSeedData(surahId: 113, verseNumber: 2, textArabic: 'مِنْ شَرِّ مَا خَلَقَ', textEnglish: 'From the evil of that which He created', juz: 30, page: 604),
    AyahSeedData(surahId: 113, verseNumber: 3, textArabic: 'وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ', textEnglish: 'And from the evil of darkness when it settles', juz: 30, page: 604),
    AyahSeedData(surahId: 113, verseNumber: 4, textArabic: 'وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ', textEnglish: 'And from the evil of the blowers in knots', juz: 30, page: 604),
    AyahSeedData(surahId: 113, verseNumber: 5, textArabic: 'وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ', textEnglish: 'And from the evil of an envier when he envies."', juz: 30, page: 604),

    // --- Surah An-Nas (114:1 - 114:6) ---
    AyahSeedData(surahId: 114, verseNumber: 1, textArabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ', textEnglish: 'Say, "I seek refuge in the Lord of mankind,', juz: 30, page: 604),
    AyahSeedData(surahId: 114, verseNumber: 2, textArabic: 'مَلِكِ النَّاسِ', textEnglish: 'The Sovereign of mankind,', juz: 30, page: 604),
    AyahSeedData(surahId: 114, verseNumber: 3, textArabic: 'إِلَٰهِ النَّاسِ', textEnglish: 'The God of mankind,', juz: 30, page: 604),
    AyahSeedData(surahId: 114, verseNumber: 4, textArabic: 'مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ', textEnglish: 'From the evil of the retreating whisperer -', juz: 30, page: 604),
    AyahSeedData(surahId: 114, verseNumber: 5, textArabic: 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ', textEnglish: 'Who whispers [evil] into the breasts of mankind -', juz: 30, page: 604),
    AyahSeedData(surahId: 114, verseNumber: 6, textArabic: 'مِنَ الْجِنَّةِ وَالنَّاسِ', textEnglish: 'From among the jinn and mankind."', juz: 30, page: 604),
  ];
}
