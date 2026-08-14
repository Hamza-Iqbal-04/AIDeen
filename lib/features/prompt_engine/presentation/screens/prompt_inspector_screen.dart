import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../domain/models/generation_snapshot.dart';
import '../../domain/models/retrieval_report.dart';
import '../providers/generation_snapshot_provider.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../../model_backend/presentation/providers/resource_monitor_providers.dart';
import '../../../model_backend/data/services/resource_monitor_service.dart';

class PromptInspectorScreen extends ConsumerStatefulWidget {
  final String chatId;

  const PromptInspectorScreen({
    super.key,
    required this.chatId,
  });

  @override
  ConsumerState<PromptInspectorScreen> createState() => _PromptInspectorScreenState();
}

class _PromptInspectorScreenState extends ConsumerState<PromptInspectorScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _skSearchController = TextEditingController();
  final TextEditingController _rmSearchController = TextEditingController();
  String _searchQuery = '';
  String _skSearchQuery = '';
  String _rmSearchQuery = '';
  String _selectedSection = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    _skSearchController.dispose();
    _rmSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(generationSnapshotProvider(widget.chatId));
    final messages = ref.watch(chatMessagesProvider(widget.chatId));

    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Prompt Debug'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [
              Tab(icon: Icon(Icons.analytics_outlined), text: 'Retrieval Diagnostics'),
              Tab(icon: Icon(Icons.code), text: 'Prompt Sections'),
              Tab(icon: Icon(Icons.timer_outlined), text: 'Timings'),
              Tab(icon: Icon(Icons.bug_report), text: 'Inference Audit'),
              Tab(icon: Icon(Icons.auto_stories_outlined), text: 'Story Knowledge Audit'),
              Tab(icon: Icon(Icons.memory_outlined), text: 'Resource Monitor'),
              Tab(icon: Icon(Icons.record_voice_over), text: 'TTS Audit'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            snapshot != null
                ? _buildDiagnosticsTab(snapshot, messages.length)
                : _buildNoSnapshotPlaceholder(),
            snapshot != null
                ? _buildPromptSectionsTab(snapshot)
                : _buildNoSnapshotPlaceholder(),
            snapshot != null
                ? _buildTimingsTab(snapshot)
                : _buildNoSnapshotPlaceholder(),
            _buildAuditTab(snapshot, messages),
            _buildStoryKnowledgeAuditTab(ref),
            _buildResourceMonitorTab(ref),
            _buildTtsAuditTab(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSnapshotPlaceholder() {
    return Center(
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
    );
  }

  Widget _buildDiagnosticsTab(GenerationSnapshot snapshot, int totalTurns) {
    final report = snapshot.retrievalReport;
    final activeTurns = snapshot.assemblerResult.activeMessages.length;

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('Prompt Assembly Summary (Generation Snapshot)', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Card(
              color: AppColors.surfaceLight,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('Final Prompt Total', '${snapshot.totalPromptTokens} / ${snapshot.contextSize} t', highlight: true),
                        _buildStat('System & Character', '${snapshot.systemTokens} t'),
                        _buildStat('Conversation History', '${snapshot.historyTokens} t'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('Story Knowledge', '${snapshot.storyKnowledgeTokens} t'),
                        _buildStat('Lorebook', '${snapshot.lorebookTokens} t'),
                        _buildStat('Memory', '${snapshot.memoryTokens} t'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('Active Messages', '$activeTurns turns'),
                        _buildStat('Total Messages', '$totalTurns turns'),
                        _buildStat('Model Name', snapshot.modelName),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (snapshot.totalPromptTokens / (snapshot.contextSize > 0 ? snapshot.contextSize : 1)).clamp(0.0, 1.0),
                        backgroundColor: AppColors.background,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          snapshot.totalPromptTokens > snapshot.contextSize * 0.9 ? AppColors.error : AppColors.primary,
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (snapshot.entityResolverState != null) ...[
              Text('Entity Resolver State', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Card(
                color: AppColors.surfaceLight,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStat('Active Entity', snapshot.entityResolverState!.primaryEntity ?? 'None', highlight: snapshot.entityResolverState!.primaryEntity != null),
                          _buildStat('Turns Since Mention', '${snapshot.entityResolverState!.turnsSincePrimaryMention} turns'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStat('Recently Retrieved', snapshot.entityResolverState!.recentlyRetrieved.isEmpty ? 'None' : snapshot.entityResolverState!.recentlyRetrieved.join(', ')),
                          _buildStat('Recently Mentioned', snapshot.entityResolverState!.recentlyMentioned.isEmpty ? 'None' : snapshot.entityResolverState!.recentlyMentioned.join(', ')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            Text('Retrieved Candidates & Injection Report', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text('All candidates evaluated by the retrieval engine and their exact injection status.', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),

            if (report.candidates.isEmpty)
              Card(
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('No dynamic lore or story knowledge candidates matched this turn.', style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                ),
              )
            else
              ...report.candidates.map((c) {
                final injectedObj = report.injected.cast<InjectedEntry?>().firstWhere(
                  (i) => i != null && i.candidate.title == c.title && i.candidate.source == c.source,
                  orElse: () => null,
                );
                final discardedObj = report.discarded.cast<DiscardedEntry?>().firstWhere(
                  (d) => d != null && d.candidate.title == c.title && d.candidate.source == c.source,
                  orElse: () => null,
                );

                final isInjected = injectedObj != null;

                return Card(
                  color: AppColors.surface,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: isInjected ? Colors.green.withValues(alpha: 0.5) : AppColors.error.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: c.source == 'story_knowledge' ? Colors.purple.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      c.source == 'story_knowledge' ? 'Story Knowledge' : 'Lorebook',
                                      style: TextStyle(fontSize: 10, color: c.source == 'story_knowledge' ? Colors.purpleAccent : Colors.lightBlueAccent),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.teal.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _formatOrigin(c.retrievalOrigin),
                                      style: const TextStyle(fontSize: 10, color: Colors.tealAccent),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isInjected ? Colors.green.withValues(alpha: 0.2) : AppColors.error.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isInjected ? 'INJECTED' : 'DISCARDED',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isInjected ? Colors.greenAccent : AppColors.error),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text('Score: ${c.score} pts', style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted)),
                            Text('Tokens: ${c.tokenCount}', style: AppTypography.monoSmall.copyWith(color: AppColors.textMuted)),
                            if (c.matchedKeyword != null && c.matchedKeyword!.isNotEmpty)
                              Text('Matched: "${c.matchedKeyword}" (${_formatReason(c.matchReason)})', style: AppTypography.monoSmall.copyWith(color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          c.content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                        ),
                        if (injectedObj != null) ...[
                          const Divider(height: 16),
                          Text('Injected Fragment Preview:', style: AppTypography.monoSmall.copyWith(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              injectedObj.injectedPromptFragment.trim(),
                              style: AppTypography.monoSmall.copyWith(color: AppColors.textPrimary, fontSize: 11),
                            ),
                          ),
                        ] else if (discardedObj != null) ...[
                          const Divider(height: 16),
                          Text('Exclusion Reason: ${discardedObj.reason}', style: AppTypography.monoSmall.copyWith(color: AppColors.error)),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptSectionsTab(GenerationSnapshot snapshot) {
    String currentText = '';
    switch (_selectedSection) {
      case 'system':
        currentText = snapshot.systemSection;
        break;
      case 'history':
        currentText = snapshot.historySection;
        break;
      case 'story':
        currentText = snapshot.storyKnowledgeSection;
        break;
      case 'lore':
        currentText = snapshot.lorebookSection;
        break;
      case 'memory':
        currentText = snapshot.memorySection;
        break;
      case 'all':
      default:
        currentText = snapshot.finalPrompt;
        break;
    }

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSectionChip('All (Final Prompt)', 'all'),
                  const SizedBox(width: 8),
                  _buildSectionChip('System & Char', 'system'),
                  const SizedBox(width: 8),
                  _buildSectionChip('History', 'history'),
                  const SizedBox(width: 8),
                  _buildSectionChip('Story Knowledge', 'story'),
                  const SizedBox(width: 8),
                  _buildSectionChip('Lorebook', 'lore'),
                  const SizedBox(width: 8),
                  _buildSectionChip('Memory', 'memory'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search in prompt section...',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16, color: AppColors.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                    onChanged: (val) {
                      setState(() => _searchQuery = val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: currentText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Copied ${_selectedSection.toUpperCase()} section to clipboard')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text('Copy Section'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: currentText.isEmpty
                    ? Center(
                        child: Text(
                          'This prompt section is empty for the current generation.',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                        ),
                      )
                    : SingleChildScrollView(
                        child: _buildHighlightedText(currentText, _searchQuery),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionChip(String label, String key) {
    final isSelected = _selectedSection == key;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceLight,
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedSection = key);
        }
      },
    );
  }

  Widget _buildHighlightedText(String text, String query) {
    if (query.isEmpty) {
      return SelectableText(
        text,
        style: AppTypography.monoSmall.copyWith(
          color: AppColors.secondary,
          fontSize: 12,
          height: 1.4,
        ),
      );
    }

    final List<TextSpan> spans = [];
    final String lowerText = text.toLowerCase();
    final String lowerQuery = query.toLowerCase();

    int start = 0;
    int idx = lowerText.indexOf(lowerQuery, start);

    while (idx != -1) {
      if (idx > start) {
        spans.add(TextSpan(
          text: text.substring(start, idx),
          style: AppTypography.monoSmall.copyWith(color: AppColors.secondary, fontSize: 12, height: 1.4),
        ));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + query.length),
        style: AppTypography.monoSmall.copyWith(
          color: Colors.black,
          fontSize: 12,
          height: 1.4,
          fontWeight: FontWeight.bold,
          backgroundColor: AppColors.primary,
        ),
      ));
      start = idx + query.length;
      idx = lowerText.indexOf(lowerQuery, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(
        text: text.substring(start),
        style: AppTypography.monoSmall.copyWith(color: AppColors.secondary, fontSize: 12, height: 1.4),
      ));
    }

    return SelectableText.rich(TextSpan(children: spans));
  }

  Widget _buildStat(String label, String value, {bool highlight = false}) {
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
          style: AppTypography.titleMedium.copyWith(color: highlight ? AppColors.primary : Colors.white, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  String _formatOrigin(String origin) {
    return switch (origin) {
      'explicit_entity' => 'Explicit Entity',
      'active_entity' => 'Active Entity',
      'recent_mention' => 'Recent Mention',
      'recent_retrieval' => 'Recent Retrieval',
      _ => 'Keyword',
    };
  }

  String _formatReason(String? reason) {
    return switch (reason) {
      'explicit_entity' => 'Explicit Entity',
      'active_entity' => 'Active Entity',
      'recently_retrieved' => 'Recently Retrieved',
      'recently_mentioned' => 'Recently Mentioned',
      'specific_keyword' => 'Specific Keyword',
      'moderate_keyword' => 'Moderate Keyword',
      'broad_keyword' => 'Broad Keyword',
      'character_identity' => 'Character Identity',
      'constant' => 'Constant',
      'pinned' => 'Pinned',
      _ => 'Standard',
    };
  }

  Widget _buildTimingsTab(GenerationSnapshot snapshot) {
    final timings = snapshot.assemblerResult.timings;
    final timingsText = '''
Generation Timestamp: ${snapshot.generationTimestamp}
Model Name: ${snapshot.modelName}

Assembly Timing Breakdown:
----------------------------------------
System & Character Tokens : ${timings.systemTokenCountMs} ms
Knowledge Retrieval       : ${timings.retrievalMs} ms
Final Prompt Token Count  : ${timings.finalTokenCountMs} ms
----------------------------------------
Total Token Count         : ${snapshot.totalPromptTokens} tokens
''';

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Last Generation Pipeline Timings (Snapshot)',
                  style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                ),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: timingsText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Timings copied to clipboard')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text('Copy Timings'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    timingsText,
                    style: AppTypography.monoSmall.copyWith(
                      color: AppColors.primary,
                      fontSize: 12,
                      height: 1.4,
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

  Widget _buildAuditTab(GenerationSnapshot? snapshot, List<ChatMessage> messages) {
    final auditMsg = messages.where((m) => m.id == 'debug-log-transient').firstOrNull;
    final logContent = auditMsg?.content;
    final promptDiffContent = snapshot?.promptPrefixDiffAudit.trim() ?? '';
    final combinedContent = [
      if (promptDiffContent.isNotEmpty) promptDiffContent,
      if (logContent != null && logContent.trim().isNotEmpty) logContent,
    ].join('\n\n');

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Inference Pipeline Audit',
                  style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                ),
                if (combinedContent.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: combinedContent));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Audit logs copied to clipboard')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 14),
                    label: const Text('Copy Logs'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: combinedContent.isEmpty
                    ? Center(
                        child: Text(
                          'No audit logs recorded for this generation.\n\nEnsure Debug Mode is enabled in Settings, then send or regenerate a message to capture logs.',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : SingleChildScrollView(
                        child: SelectableText(
                          combinedContent,
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.secondary,
                            fontSize: 12,
                            height: 1.4,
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

  Widget _buildStoryKnowledgeAuditTab(WidgetRef ref) {
    // Story Knowledge logging was reverted in 80792ac.
    // The new logger will be re-implemented alongside Chub cards.
    String combinedLog = 'Story Knowledge logging is temporarily disabled while we transition to Chub cards.';

    final query = _skSearchQuery.toLowerCase().trim();
    String displayContent = combinedLog;
    if (query.isNotEmpty && combinedLog.isNotEmpty) {
      final lines = combinedLog.split('\n');
      final matching = lines.where((l) => l.toLowerCase().contains(query)).toList();
      displayContent = matching.isNotEmpty
          ? matching.join('\n')
          : 'No log lines match "$query"';
    }

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Story Knowledge & Narrative State Audit',
                    style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (combinedLog.isNotEmpty) ...[
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: combinedLog));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Story Knowledge logs copied to clipboard')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 14),
                    label: const Text('Copy Logs'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            if (combinedLog.isNotEmpty)
              TextField(
                controller: _skSearchController,
                decoration: InputDecoration(
                  hintText: 'Filter log output...',
                  hintStyle: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                  suffixIcon: _skSearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            setState(() {
                              _skSearchController.clear();
                              _skSearchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                  ),
                ),
                style: AppTypography.bodySmall,
                onChanged: (val) {
                  setState(() {
                    _skSearchQuery = val;
                  });
                },
              ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: combinedLog.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_stories_outlined, size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 8),
                            Text(
                              'No Story Knowledge logs recorded yet.',
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24.0),
                              child: Text(
                                'Extraction, validation, database writes, and narrative state diagnostics will automatically appear here when background memory extraction runs.',
                                style: AppTypography.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: SelectableText(
                          displayContent,
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.primary,
                            fontSize: 11,
                            height: 1.4,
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

  Widget _buildTtsAuditTab(WidgetRef ref) {
    final ttsLogContent = ref.watch(ttsDiagnosticLogsProvider).trim();

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TTS Native Inference Audit',
                  style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                ),
                if (ttsLogContent.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: ttsLogContent));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('TTS logs copied to clipboard')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text('Copy Logs'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: ttsLogContent.isEmpty
                    ? Center(
                        child: Text(
                          'No TTS Native logs recorded for this generation.\n\nEnsure audio generation ran successfully or check for complete crash.',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : SingleChildScrollView(
                        child: SelectableText(
                          ttsLogContent,
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.secondary,
                            fontSize: 12,
                            height: 1.4,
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

  Widget _buildResourceMonitorTab(WidgetRef ref) {
    final statsAsync = ref.watch(developerResourceStatsProvider);
    final stats = statsAsync.valueOrNull ?? const DeveloperResourceStats();
    final logLines = stats.diagnosticLogs;
    final query = _rmSearchQuery.toLowerCase().trim();

    List<String> filteredLines = logLines;
    if (query.isNotEmpty) {
      filteredLines = logLines.where((l) => l.toLowerCase().contains(query)).toList();
    }
    final displayContent = filteredLines.join('\n');

    String formatBytes(int bytes) {
      if (bytes <= 0) return '0 MB';
      final gb = bytes / (1024 * 1024 * 1024);
      if (gb >= 0.1) return '${gb.toStringAsFixed(2)} GB';
      final mb = bytes / (1024 * 1024);
      return '${mb.toStringAsFixed(1)} MB';
    }

    String formatThermal(int state) {
      switch (state) {
        case 0:
          return '0: Nominal (🟢)';
        case 1:
          return '1: Fair (🟡)';
        case 2:
          return '2: Serious (🟠)';
        case 3:
          return '3: Critical (🔴)';
        default:
          return 'N/A';
      }
    }

    return ResponsiveContainer(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Live Stats Cards
            Card(
              color: AppColors.surfaceLight,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('Resident RAM', formatBytes(stats.appResidentMemoryBytes), highlight: true),
                        _buildStat('Physical Total', formatBytes(stats.totalPhysicalMemoryBytes)),
                        _buildStat('Available RAM', formatBytes(stats.availableSystemMemoryBytes)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('GGUF Model', formatBytes(stats.ggufModelBytes)),
                        _buildStat('Active Backend', stats.activeBackendName),
                        _buildStat('Thermal State', formatThermal(stats.thermalState)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat('Generation Speed', '${stats.tokensPerSecond.toStringAsFixed(1)} tok/s'),
                        _buildStat('TTFT', '${stats.timeToFirstTokenSeconds.toStringAsFixed(2)}s'),
                        _buildStat('Monitor Status', stats.isGenerating ? '🟢 Generating' : '⚪ Idle'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Header & Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Resource Monitor Lifecycle & Polling Trace (${logLines.length} events)',
                    style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (logLines.isNotEmpty) ...[
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    tooltip: 'Clear Logs',
                    onPressed: () {
                      ref.read(resourceMonitorServiceProvider).clearLogs();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Resource Monitor logs cleared')),
                      );
                    },
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: logLines.join('\n')));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Resource Monitor logs copied to clipboard')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 14),
                    label: const Text('Copy Logs'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            // Search / Filter
            if (logLines.isNotEmpty)
              TextField(
                controller: _rmSearchController,
                decoration: InputDecoration(
                  hintText: 'Filter lifecycle events (e.g. START, STOP, Poll, native)...',
                  hintStyle: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                  suffixIcon: _rmSearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            setState(() {
                              _rmSearchController.clear();
                              _rmSearchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                  ),
                ),
                style: AppTypography.bodySmall,
                onChanged: (val) {
                  setState(() {
                    _rmSearchQuery = val;
                  });
                },
              ),
            const SizedBox(height: 12),
            // Log Content Box
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: logLines.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.memory_outlined, size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 8),
                            Text(
                              'Waiting for Resource Monitor lifecycle events...',
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'START, STOP, timer polling, and native platform channel metrics will appear here in real-time.',
                              style: AppTypography.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: SelectableText(
                          displayContent.isEmpty ? 'No lines match "$_rmSearchQuery"' : displayContent,
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.primary,
                            fontSize: 11,
                            height: 1.4,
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
