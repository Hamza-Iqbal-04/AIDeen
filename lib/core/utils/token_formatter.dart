import 'package:intl/intl.dart';

class TokenFormatter {
  TokenFormatter._();

  static final NumberFormat _formatter = NumberFormat('#,###');

  /// Formats raw token counts to human-readable format.
  /// Example: 180 -> "180", 2520 -> "2.5K", 10540 -> "10.5K"
  static String formatTokenCount(int count) {
    if (count < 0) return '0';
    if (count < 1000) {
      return count.toString();
    }
    double thousands = count / 1000.0;
    return '${thousands.toStringAsFixed(1)}K';
  }

  /// Formats count with commas, e.g. 4096 -> "4,096"
  static String formatWithCommas(int count) {
    if (count < 0) return '0';
    return _formatter.format(count);
  }

  /// Formats context usage as a string ratio: "2,425 / 4,096"
  static String formatContextRatio(int used, int max) {
    return '${formatWithCommas(used)} / ${formatWithCommas(max)}';
  }

  /// Returns the percentage of context used as a decimal between 0.0 and 1.0.
  static double getUsagePercent(int used, int max) {
    if (max <= 0) return 0.0;
    return (used / max).clamp(0.0, 1.0);
  }
}
