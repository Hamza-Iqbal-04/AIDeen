import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/services/adhkar_catalog.dart';
import '../providers/deen_providers.dart';

class AdhkarTasbihSheet extends ConsumerWidget {
  final DailySunnahItem item;

  const AdhkarTasbihSheet({super.key, required this.item});

  static void show(BuildContext context, DailySunnahItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AdhkarTasbihSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sunnahState = ref.watch(dailySunnahsProvider);
    final currentItem = sunnahState.items.firstWhere(
      (i) => i.id == item.id,
      orElse: () => item,
    );
    final phrases = AdhkarCatalog.phrasesForSunnah(item.id);
    final isDark = AppColors.isDark(context);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Container(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.88),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderOf(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentItem.title,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentItem.subtitle,
                          style: TextStyle(
                            color: AppColors.textMutedOf(context),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceInsetOf(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Done',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 0.5, thickness: 0.5, color: AppColors.borderOf(context)),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                shrinkWrap: true,
                itemCount: phrases.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final phrase = phrases[index];
                  final count = sunnahState.phraseCounts[phrase.id] ?? 0;
                  final isDone = count >= phrase.targetCount;

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInsetOf(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDone
                            ? AppColors.emerald.withValues(alpha: 0.45)
                            : AppColors.borderOf(context),
                        width: isDone ? 1.0 : 0.5,
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                phrase.title,
                                style: TextStyle(
                                  color: AppColors.textPrimaryOf(context),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDone
                                    ? AppColors.emerald.withValues(alpha: 0.14)
                                    : AppColors.surfaceOf(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDone
                                      ? AppColors.emerald.withValues(alpha: 0.4)
                                      : AppColors.borderOf(context),
                                  width: 0.5,
                                ),
                              ),
                              child: Text(
                                '$count / ${phrase.targetCount}',
                                style: TextStyle(
                                  color: isDone
                                      ? AppColors.emerald
                                      : AppColors.textPrimaryOf(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          phrase.arabic,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 22,
                            height: 1.85,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          phrase.transliteration,
                          style: TextStyle(
                            color: AppColors.textSecondaryOf(context),
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          phrase.translation,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                phrase.reference,
                                style: TextStyle(
                                  color: AppColors.textMutedOf(context),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (count > 0)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Reset counter',
                                onPressed: () => ref
                                    .read(dailySunnahsProvider.notifier)
                                    .resetPhrase(phrase.id),
                                icon: Icon(
                                  CupertinoIcons.arrow_counterclockwise,
                                  size: 16,
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () async {
                                final nextVal =
                                    count < phrase.targetCount ? count + 1 : 0;
                                if (nextVal == phrase.targetCount) {
                                  await HapticFeedback.mediumImpact();
                                } else {
                                  await HapticFeedback.lightImpact();
                                }
                                await ref
                                    .read(dailySunnahsProvider.notifier)
                                    .incrementPhrase(
                                      phrase.id,
                                      phrase.targetCount,
                                    );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? AppColors.emerald
                                      : (isDark
                                          ? Colors.white
                                          : const Color(0xFF1C1C1E)),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  isDone ? 'Reset' : 'Count +1',
                                  style: TextStyle(
                                    color: isDone
                                        ? Colors.white
                                        : (isDark ? Colors.black : Colors.white),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor:
                        isDark ? Colors.white : const Color(0xFF1C1C1E),
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () async {
                    await ref
                        .read(dailySunnahsProvider.notifier)
                        .setCompleted(currentItem.id, !currentItem.isCompleted);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(
                    currentItem.isCompleted
                        ? 'Completed Today (Tap to Undo)'
                        : 'Mark ${currentItem.title} Completed',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
