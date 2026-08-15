import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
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

    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 2.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(CupertinoIcons.checkmark_shield_fill, size: 12, color: AppColors.secondary),
                SizedBox(width: 4),
                Text(
                  'CITED EVIDENCE',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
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
                  ? CupertinoIcons.book_fill
                  : isHadith
                      ? CupertinoIcons.doc_text_fill
                      : isWeb
                          ? CupertinoIcons.globe
                          : CupertinoIcons.sparkles;

              final Color accentColor = citation.isVerified
                  ? AppColors.secondary
                  : AppColors.warning;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => SourceDetailBottomSheet.show(context, citation),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accentColor.withAlpha(120),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(typeIcon, size: 12, color: accentColor),
                        const SizedBox(width: 5),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            citation.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          citation.isVerified
                              ? CupertinoIcons.checkmark_circle_fill
                              : CupertinoIcons.exclamationmark_circle_fill,
                          size: 11,
                          color: accentColor,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
