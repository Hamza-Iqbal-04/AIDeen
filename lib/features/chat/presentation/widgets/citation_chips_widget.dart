import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';
import 'source_detail_bottom_sheet.dart';

class CitationChipsWidget extends StatelessWidget {
  final List<CitationRecord> citations;

  const CitationChipsWidget({
    super.key,
    required this.citations,
  });

  @override
  Widget build(BuildContext context) {
    if (citations.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 2.0),
      child: Wrap(
        spacing: 6.0,
        runSpacing: 6.0,
        children: citations.map((citation) {
          final isQuran = citation.sourceId.toLowerCase().contains('quran') ||
              citation.title.toLowerCase().contains('quran');
          final isHadith = citation.sourceId.toLowerCase().contains('bukhari') ||
              citation.sourceId.toLowerCase().contains('muslim') ||
              citation.title.toLowerCase().contains('hadith');
          final isWeb = citation.sourceOrigin == 'web';

          final IconData typeIcon = isQuran
              ? CupertinoIcons.book
              : isHadith
                  ? CupertinoIcons.doc_text
                  : isWeb
                      ? CupertinoIcons.globe
                      : CupertinoIcons.bookmark;

          final Color iconColor = citation.isVerified
              ? const Color(0xFF34C759)
              : const Color(0xFFFF9500);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => SourceDetailBottomSheet.show(context, citation),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(typeIcon, size: 12, color: iconColor),
                    const SizedBox(width: 5),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(
                        citation.title,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      citation.isVerified
                          ? CupertinoIcons.checkmark_seal_fill
                          : CupertinoIcons.exclamationmark_circle,
                      size: 11,
                      color: iconColor,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
