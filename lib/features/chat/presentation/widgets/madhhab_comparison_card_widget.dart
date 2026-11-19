import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/madhhab_comparison.dart';

class MadhhabComparisonCardWidget extends StatelessWidget {
  final MadhhabComparisonData data;

  const MadhhabComparisonCardWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isIOS = theme.platform == TargetPlatform.iOS;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 89 : 10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: isDark ? const Color(0xFF161618) : const Color(0xFFF7F7F9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isIOS ? CupertinoIcons.square_grid_2x2 : Icons.balance_outlined,
                      size: 13.5,
                      color: const Color(0xFF8E8E93),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      data.title.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF8E8E93),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    final buffer = StringBuffer('${data.title}\n\n');
                    for (final op in data.opinions) {
                      buffer.writeln(
                        '• ${op.schoolName}: ${op.ruling}${op.verdict != null ? ' (${op.verdict})' : ''}',
                      );
                    }
                    Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Comparison copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isIOS ? CupertinoIcons.doc_on_clipboard : Icons.copy_rounded,
                          size: 12,
                          color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: TextStyle(
                            color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Hairline separator
          Divider(
            height: 0.5,
            thickness: 0.5,
            color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
          ),

          // Opinions List
          for (int i = 0; i < data.opinions.length; i++) ...[
            _buildOpinionRow(context, data.opinions[i], isDark),
            if (i < data.opinions.length - 1)
              Divider(
                height: 0.5,
                thickness: 0.5,
                color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildOpinionRow(
    BuildContext context,
    MadhhabSchoolOpinion opinion,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  opinion.schoolName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  opinion.ruling,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: isDark ? const Color(0xFF8E8E93) : const Color(0xFF636366),
                  ),
                ),
              ],
            ),
          ),
          if (opinion.verdict != null && opinion.verdict!.trim().isNotEmpty) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                opinion.verdict!.trim(),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF48484A),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
