import '../models/prayer_times.dart';

class HijriDateCalculator {
  HijriDateCalculator._();

  static const List<String> _monthNames = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ];

  /// Converts a local Gregorian [date] to an approximate civil Hijri date
  /// using the standard tabular Islamic calendar Julian Day algorithm.
  static HijriDate fromGregorian(DateTime date) {
    var y = date.year;
    var m = date.month;
    final d = date.day;

    if (m < 3) {
      y -= 1;
      m += 12;
    }

    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    final jdn = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524;

    final l = jdn - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    var rem = l - 10631 * n + 354;
    final j = ((10985 - rem) ~/ 5316) * ((50 * rem) ~/ 17719) +
        (rem ~/ 5670) * ((43 * rem) ~/ 15238);
    rem = rem -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;

    final hijriMonth = ((24 * rem) ~/ 709).clamp(1, 12);
    final hijriDay = (rem - (709 * hijriMonth) ~/ 24).clamp(1, 30);
    final hijriYear = 30 * n + j - 30;

    return HijriDate(
      year: hijriYear,
      month: hijriMonth,
      day: hijriDay,
      monthName: _monthNames[hijriMonth - 1],
    );
  }
}
