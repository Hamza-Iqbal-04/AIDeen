import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../prompt_engine/presentation/providers/generation_snapshot_provider.dart';
import '../../../prompt_engine/domain/models/retrieval_report.dart';

class LoreInspectorScreen extends ConsumerWidget {
  final String chatId;

  const LoreInspectorScreen({
    super.key,
    required this.chatId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(generationSnapshotProvider(chatId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lore Inspector'),
      ),
      body: ResponsiveContainer(
        maxWidth: 800,
        child: snapshot == null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.history_edu_outlined, size: 48, color: AppColors.textMuted),
                    const SizedBox(height: 8),
                    Text(
                      'No generation snapshot recorded yet.',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Send a message or regenerate a response in this chat to capture runtime diagnostics.',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              )
            : _buildSnapshotView(snapshot.retrievalReport),
      ),
    );
  }

  Widget _buildSnapshotView(RetrievalReport report) {
    final injected = report.injected;
    final discarded = report.discarded;
    final allCandidates = report.candidates;
    
    // Any candidate not explicitly in injected or discarded (e.g. failed threshold)
    final injectedTitles = injected.map((e) => e.candidate.title).toSet();
    final discardedTitles = discarded.map((e) => e.candidate.title).toSet();
    final otherExcluded = allCandidates.where((c) => 
        !injectedTitles.contains(c.title) && !discardedTitles.contains(c.title)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryHeader(report),
        const SizedBox(height: 20),

        if (injected.isNotEmpty) ...[
          Text(
            'Injected Entries (${injected.length})',
            style: AppTypography.titleSmall.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          ...injected.map((e) => _ScoredEntryCard(
            candidate: e.candidate,
            isExcluded: false,
            statusBadge: 'INJECTED',
            reasonText: e.injectionReason,
            badgeColor: AppColors.primary,
          )),
          const SizedBox(height: 24),
        ],

        if (discarded.isNotEmpty) ...[
          Text(
            'Discarded by Budget (${discarded.length})',
            style: AppTypography.titleSmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          ...discarded.map((e) => _ScoredEntryCard(
            candidate: e.candidate,
            isExcluded: true,
            statusBadge: 'BUDGET FULL',
            reasonText: e.reason,
            badgeColor: AppColors.warning,
          )),
          const SizedBox(height: 24),
        ],

        if (otherExcluded.isNotEmpty) ...[
          Text(
            'Failed Threshold / Excluded (${otherExcluded.length})',
            style: AppTypography.titleSmall.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          ...otherExcluded.map((c) => _ScoredEntryCard(
            candidate: c,
            isExcluded: true,
            statusBadge: c.passedThreshold ? 'EXCLUDED' : 'BELOW THRESHOLD',
            reasonText: c.passedThreshold ? null : 'Score: ${c.score} pts (requires >= 8 pts)',
            badgeColor: AppColors.error,
          )),
        ],
      ],
    );
  }

  Widget _buildSummaryHeader(RetrievalReport report) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lore Retrieval Summary (Generation Snapshot)',
            style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Injected Entries', '${report.injected.length}'),
              _buildStatItem('Lorebook Tokens', '${report.lorebookTokens} t'),
              _buildStatItem('Story Knowledge', '${report.storyKnowledgeTokens} t'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Total Scanned', '${report.candidates.length}'),
              _buildStatItem('Dynamic Budget', '${report.dynamicBudget} t'),
              _buildStatItem('Remaining Budget', '${report.remainingBudget} t'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ScoredEntryCard extends StatefulWidget {
  final ScoredEntry candidate;
  final bool isExcluded;
  final String statusBadge;
  final String? reasonText;
  final Color badgeColor;

  const _ScoredEntryCard({
    required this.candidate,
    required this.isExcluded,
    required this.statusBadge,
    this.reasonText,
    required this.badgeColor,
  });

  @override
  State<_ScoredEntryCard> createState() => _ScoredEntryCardState();
}

class _ScoredEntryCardState extends State<_ScoredEntryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final candidate = widget.candidate;
    final isExcluded = widget.isExcluded;

    return Card(
      color: isExcluded ? AppColors.surface.withAlpha(128) : AppColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isExcluded ? AppColors.border : AppColors.primary.withAlpha(100),
          width: isExcluded ? 0.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '[${candidate.source.toUpperCase()}] ',
                              style: AppTypography.monoSmall.copyWith(
                                color: AppColors.secondary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                candidate.title,
                                style: AppTypography.titleSmall.copyWith(
                                  color: isExcluded ? AppColors.textSecondary : AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Score: ${candidate.score} pts',
                              style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                            ),
                            Text('·', style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted)),
                            Text(
                              '${candidate.tokenCount} tokens',
                              style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                            ),
                            Text('·', style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted)),
                            Text(
                              'Origin: ${candidate.retrievalOrigin}',
                              style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: widget.badgeColor.withAlpha(40),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.statusBadge,
                      style: AppTypography.monoSmall.copyWith(
                        color: widget.badgeColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              if (widget.reasonText != null && widget.reasonText!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.reasonText!,
                  style: AppTypography.monoSmall.copyWith(
                    color: isExcluded ? AppColors.textMuted : AppColors.textSecondary,
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],

              if (candidate.matchedKeyword != null && candidate.matchedKeyword!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isExcluded ? AppColors.surfaceLight : AppColors.secondary.withAlpha(40),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isExcluded ? AppColors.border : AppColors.secondary.withAlpha(80),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        'Matched: ${candidate.matchedKeyword}',
                        style: AppTypography.monoSmall.copyWith(
                          color: isExcluded ? AppColors.textMuted : AppColors.secondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              if (_expanded) ...[
                const Divider(height: 16),
                Text(
                  candidate.content,
                  style: AppTypography.bodySmall.copyWith(
                    color: isExcluded ? AppColors.textSecondary : AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ] else ...[
                const SizedBox(height: 6),
                Text(
                  candidate.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
