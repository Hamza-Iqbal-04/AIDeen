import 'dart:convert';
import 'dart:developer' as developer;
import '../../../model_backend/domain/repositories/model_repository.dart';
import '../../../model_backend/domain/entities/sampling_params.dart';
import '../../../model_backend/domain/entities/model_info.dart';
import '../../domain/entities/story_knowledge.dart';
import '../../domain/repositories/story_knowledge_repository.dart';
import '../../../chat/data/models/prompt_assembler.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import 'story_knowledge_logger.dart';
import 'generator_queue_manager.dart';

class StoryKnowledgeCompactor {
  static const bool debugCompaction = true;

  // Character-count pre-filter: skip tokenizer calls for small entries.
  // If content is shorter than this, it cannot possibly exceed the token
  // threshold (≈ 4 chars/token is a safe lower bound).
  static const int _charPrefilterMultiplier = 3; // conservative: 3 chars ≈ 1 token

  // Categories eligible for compaction. General is excluded.
  static const Set<String> livingStateCategories = {
    'character', 'relationship', 'location',
    'goal', 'item', 'world_state', 'faction', 'event'
  };

  final ModelRepository modelRepo;
  final StoryKnowledgeRepository skRepo;
  final StoryKnowledgeLogger logger;
  final GeneratorQueueManager queueManager;

  StoryKnowledgeCompactor({
    required this.modelRepo,
    required this.skRepo,
    required this.logger,
    required this.queueManager,
  });

  /// Checks Living State entries that were modified in the current extraction
  /// pass ([onlyTitles] is REQUIRED) and compacts those that exceed
  /// [thresholdTokens]. Runs inside the shared queue so it never races with
  /// extraction or assistant generation.
  ///
  /// Two-stage filtering:
  ///  1. Fast character pre-filter: skip tokenizer call if content is short.
  ///  2. Exact token count via [modelRepo.countTokens] for entries that pass.
  Future<void> compactIfNeeded({
    required String chatId,
    required Set<String> onlyTitles,    // Mandatory: titles modified this pass
    required int thresholdTokens,       // default 300
    required int targetMaxTokens,       // default 200
    required ChatDefaultsState chatDefaults,
  }) async {
    if (onlyTitles.isEmpty) return;

    await queueManager.queueTask<void>(() async {
      if (!modelRepo.isLoaded) {
        developer.log('Compaction skipped: no model loaded.', name: 'SKCompactor');
        return;
      }

      final allEntries = await skRepo.getEntries(chatId);

      // Phase 1: category + pin/authority + title filter (no I/O)
      final phase1 = allEntries.where((e) =>
        livingStateCategories.contains(e.category) &&
        skRepo.canAIModify(e) &&
        onlyTitles.contains(e.title)
      ).toList();

      if (phase1.isEmpty) return;

      // Phase 2: character pre-filter (cheap heuristic — skip tokenizer call)
      final charThreshold = thresholdTokens * _charPrefilterMultiplier;
      final phase2 = phase1.where((e) => e.content.length > charThreshold).toList();

      if (phase2.isEmpty) {
        developer.log('Compaction: all modified entries below char pre-filter.', name: 'SKCompactor');
        return;
      }

      // Phase 3: exact token count — only for entries that passed phase 2
      final List<({StoryKnowledge entry, int tokensBefore})> candidates = [];
      for (final entry in phase2) {
        try {
          final tokens = await modelRepo.countTokens(entry.content);
          if (tokens > thresholdTokens) {
            candidates.add((entry: entry, tokensBefore: tokens));
          } else {
            developer.log(
              'Compaction: "${entry.title}" passed char filter but is only $tokens tokens — skipping.',
              name: 'SKCompactor',
            );
          }
        } catch (_) {
          // If tokenizer call fails, skip this entry conservatively.
        }
      }

      if (candidates.isEmpty) {
        developer.log('Compaction: no entries exceed token threshold.', name: 'SKCompactor');
        return;
      }

      developer.log(
        'Compaction: ${candidates.length} candidate(s) to compact (threshold: $thresholdTokens tokens).',
        name: 'SKCompactor',
      );

      // ── BEFORE/AFTER BUDGET TABLE ──────────────────────────────────────────
      // Collect before-token counts for the budget summary log.
      // We already have them from Phase 3. After compaction, we re-collect
      // after-token counts and print the full table.
      final Map<String, int> tokensBefore = {
        for (final c in candidates) c.entry.title: c.tokensBefore,
      };
      final Map<String, int> tokensAfter = {};
      // ──────────────────────────────────────────────────────────────────────

      for (final c in candidates) {
        final afterTokens = await _compactEntry(
          c.entry,
          c.tokensBefore,
          targetMaxTokens,
          thresholdTokens,
          chatDefaults,
        );
        if (afterTokens != null) {
          tokensAfter[c.entry.title] = afterTokens;
        } else {
          tokensAfter[c.entry.title] = c.tokensBefore; // failed/skipped — no change
        }
      }

      // Emit the budget summary block
      _logBudgetSummary(tokensBefore, tokensAfter);
    });
  }

  /// Manual full-scan compaction. Compacts ALL eligible Living State entries
  /// for the given chat, not just those modified in the current pass.
  /// Identical safety guarantees: pinned and event entries are always skipped.
  Future<({int compacted, int tokensSaved})> compactAll({
    required String chatId,
    required int thresholdTokens,
    required int targetMaxTokens,
    required ChatDefaultsState chatDefaults,
  }) async {
    return await queueManager.queueTask<({int compacted, int tokensSaved})>(() async {
      if (!modelRepo.isLoaded) return (compacted: 0, tokensSaved: 0);

      final allEntries = await skRepo.getEntries(chatId);

      // Full scan: no onlyTitles filter. Phase 2 + Phase 3 still apply.
      final phase1 = allEntries.where((e) =>
        livingStateCategories.contains(e.category) && skRepo.canAIModify(e)
      ).toList();

      final charThreshold = thresholdTokens * _charPrefilterMultiplier;
      final phase2 = phase1.where((e) => e.content.length > charThreshold).toList();

      final List<({StoryKnowledge entry, int tokensBefore})> candidates = [];
      for (final entry in phase2) {
        try {
          final tokens = await modelRepo.countTokens(entry.content);
          if (tokens > thresholdTokens) candidates.add((entry: entry, tokensBefore: tokens));
        } catch (_) {}
      }

      if (candidates.isEmpty) return (compacted: 0, tokensSaved: 0);

      final Map<String, int> beforeMap = { for (final c in candidates) c.entry.title: c.tokensBefore };
      final Map<String, int> afterMap = {};
      int compactedCount = 0;

      for (final c in candidates) {
        final after = await _compactEntry(
          c.entry, 
          c.tokensBefore, 
          targetMaxTokens, 
          thresholdTokens, 
          chatDefaults,
        );
        if (after != null) {
          afterMap[c.entry.title] = after;
          compactedCount++;
        } else {
          afterMap[c.entry.title] = c.tokensBefore;
        }
      }

      _logBudgetSummary(beforeMap, afterMap);

      final totalBefore = beforeMap.values.fold(0, (a, b) => a + b);
      final totalAfter = afterMap.values.fold(0, (a, b) => a + b);
      return (compacted: compactedCount, tokensSaved: totalBefore - totalAfter);
    });
  }

  /// Logs a formatted before/after budget table for all compacted entries.
  void _logBudgetSummary(
    Map<String, int> before,
    Map<String, int> after,
  ) {
    final allTitles = before.keys.toList();
    if (allTitles.isEmpty) return;

    final buf = StringBuffer();
    buf.writeln('\n══════════════════════════════════════════');
    buf.writeln('STORY KNOWLEDGE BUDGET — COMPACTION PASS');
    buf.writeln('══════════════════════════════════════════');
    buf.writeln('Before compaction:');
    for (final title in allTitles) {
      final t = before[title] ?? 0;
      buf.writeln('  ${title.padRight(24, '.')} $t tokens');
    }
    buf.writeln('');
    buf.writeln('After compaction:');
    for (final title in allTitles) {
      final t = after[title] ?? 0;
      buf.writeln('  ${title.padRight(24, '.')} $t tokens');
    }
    buf.writeln('');
    final totalBefore = before.values.fold(0, (a, b) => a + b);
    final totalAfter = after.values.fold(0, (a, b) => a + b);
    final saved = totalBefore - totalAfter;
    buf.writeln('Total reduction: $saved tokens ($totalBefore → $totalAfter tokens)');
    buf.writeln('══════════════════════════════════════════');
    developer.log(buf.toString(), name: 'SKCompactor');
  }

  /// Returns the token count of the saved content, or null if the entry
  /// was skipped (preempted / error / empty output).
  Future<int?> _compactEntry(
    StoryKnowledge entry,
    int tokensBefore,
    int targetMaxTokens,
    int thresholdTokens,
    ChatDefaultsState chatDefaults,
  ) async {
    if (!skRepo.canAIModify(entry)) return null;
    final prompt = _buildCompactionPrompt(entry, targetMaxTokens);

    ModelInfo? modelInfo = modelRepo.activeModel;
    if (chatDefaults.skModelProvider == 'dedicated' &&
        chatDefaults.skDedicatedModelId.isNotEmpty) {
      try {
        final discovered = await modelRepo.discoverModels();
        modelInfo = discovered.cast<ModelInfo?>().firstWhere(
          (m) => m?.path == chatDefaults.skDedicatedModelId,
          orElse: () => modelRepo.activeModel,
        );
      } catch (_) {}
    }

    if (modelInfo == null) return null;

    final formattedPrompt = PromptAssembler.formatSingleInstruction(
      format: modelInfo.promptFormatOverride ?? modelInfo.detectedFormat,
      instruction: prompt,
      customTemplate: modelInfo.customPromptTemplate,
    );

    if (debugCompaction) {
      developer.log(
        '--- COMPACTION START: [${entry.category}] "${entry.title}" ---\n'
        '  Before: $tokensBefore tokens / ${entry.content.length} chars',
        name: 'SKCompactor',
      );
    }

    String rawOutput = '';
    try {
      if (modelRepo.currentOwner == GenerationOwner.assistant) {
        developer.log('Compaction preempted: assistant is active.', name: 'SKCompactor');
        return null;
      }

      final stream = modelRepo.generate(
        formattedPrompt,
        const SamplingParams(temperature: 0.1, topP: 0.9, topK: 40),
        stopSequences: const [
          '</s>', '<|eot_id|>', '<|im_end|>', '<|end_of_text|>',
          '<|end|>', '[/INST]', '<end_of_turn>',
        ],
        owner: GenerationOwner.storyKnowledge,
      );

      final buffer = StringBuffer();
      await for (final chunk in stream) {
        buffer.write(chunk);
      }
      rawOutput = buffer.toString().trim();

      if (rawOutput.isEmpty) {
        developer.log('Compaction: empty output for "${entry.title}", skipping.', name: 'SKCompactor');
        return null;
      }

      // Strip possible markdown fences
      String cleanedOutput = rawOutput;
      if (cleanedOutput.startsWith('```')) {
        cleanedOutput = cleanedOutput.replaceFirst(RegExp(r'^```[a-z]*\n?'), '').trim();
        if (cleanedOutput.endsWith('```')) {
          cleanedOutput = cleanedOutput.substring(0, cleanedOutput.length - 3).trim();
        }
      }

      String compactedContent = '';
      List<String> modelKeywords = const [];

      // Structured JSON parse
      try {
        if (cleanedOutput.startsWith('{')) {
          String jsonStr = cleanedOutput.trim();
          if (!jsonStr.endsWith('}')) jsonStr += '}';
          final dynamic decoded = jsonDecode(jsonStr);
          if (decoded is Map<String, dynamic>) {
            if (decoded['content'] is String) {
              compactedContent = (decoded['content'] as String).trim();
            }
            if (decoded['keywords'] is List) {
              modelKeywords = (decoded['keywords'] as List)
                  .map((k) => k.toString().trim())
                  .where((k) => k.isNotEmpty)
                  .toList();
            }
          }
        }
      } catch (e) {
        developer.log('Compaction: JSON parse failed for "${entry.title}": $e. Using plain text.', name: 'SKCompactor');
      }

      // Fallback: use raw output as plain content if JSON parse missed
      if (compactedContent.isEmpty) {
        compactedContent = cleanedOutput;
      }
      if (compactedContent.isEmpty) return null;

      // KEYWORD MERGE: union of existing + model-suggested, deduplicated
      // The existing keyword list is NEVER replaced — only extended.
      final mergedKeywordsLower = <String>{};
      final mergedKeywords = <String>[];
      for (final kw in [...entry.keywords, ...modelKeywords]) {
        final lower = kw.toLowerCase();
        if (mergedKeywordsLower.add(lower)) {
          // Prefer original casing from existing list; fall back to model casing.
          final original = entry.keywords.firstWhere(
            (k) => k.toLowerCase() == lower,
            orElse: () => kw,
          );
          mergedKeywords.add(original);
        }
      }

      // ── POST-COMPACTION SAFETY CHECK ──────────────────────────────────────
      // Measure after-token count. Save regardless — even if the model did not
      // meet the target size, the compacted version is still shorter than before.
      // Do NOT retry immediately. The entry will be eligible for compaction again
      // only if it grows further in a future extraction pass.
      int finalTokenCount = 0;
      try {
        finalTokenCount = await modelRepo.countTokens(compactedContent);
      } catch (_) {
        finalTokenCount = (compactedContent.length / 4).round();
      }

      final reductionPct = tokensBefore > 0
          ? (((tokensBefore - finalTokenCount) / tokensBefore) * 100).toStringAsFixed(1)
          : '0.0';

      developer.log(
        '--- COMPACTION RESULT: [${entry.category}] "${entry.title}" ---\n'
        '  Before : $tokensBefore tokens\n'
        '  After  : $finalTokenCount tokens\n'
        '  Reduced: $reductionPct%\n'
        '  Keywords: ${entry.keywords.length} → ${mergedKeywords.length}',
        name: 'SKCompactor',
      );

      if (finalTokenCount > thresholdTokens) {
        developer.log(
          'Compaction incomplete for "${entry.title}": '
          '$finalTokenCount tokens still exceeds threshold ($thresholdTokens). '
          'Saving anyway. Will retry only if entry grows further.',
          name: 'SKCompactor',
        );
      }
      // ─────────────────────────────────────────────────────────────────────

      final compacted = entry.copyWith(
        content: compactedContent,
        keywords: mergedKeywords,
        updatedAt: DateTime.now(),
        // id, chatId, category, title, importance, pinned, source,
        // confidence, lastChunkIndex, createdAt — all preserved via copyWith
      );
      await skRepo.saveEntry(compacted, isAI: true);

      await logger.logExtraction(
        chatId: entry.chatId,
        prompt: formattedPrompt,
        response: rawOutput,
      );

      return finalTokenCount;
    } on GenerationPreemptedException {
      developer.log('Compaction preempted for "${entry.title}".', name: 'SKCompactor');
      return null;
    } catch (e, stack) {
      developer.log('Compaction failed for "${entry.title}": $e', name: 'SKCompactor');
      await logger.logExtraction(
        chatId: entry.chatId,
        prompt: formattedPrompt,
        response: rawOutput,
        error: '$e\n$stack',
      );
      // Never rethrow — compaction failures are always silent.
      return null;
    }
  }

  String _buildCompactionPrompt(StoryKnowledge entry, int targetMaxTokens) {
    final buffer = StringBuffer();
    buffer.writeln('You are a world-state compaction engine. Your task is to rewrite the following Story Knowledge entry.');
    buffer.writeln('');
    buffer.writeln('Entry category: ${entry.category}');
    buffer.writeln('Entry title: ${entry.title}');
    buffer.writeln('Current keywords: ${entry.keywords.join(', ')}');
    buffer.writeln('');
    buffer.writeln('Current content:');
    buffer.writeln(entry.content);
    buffer.writeln('');
    buffer.writeln('RULES:');
    buffer.writeln('1. Preserve ALL long-term facts unless they have been explicitly superseded or contradicted by a later fact in the same entry.');
    buffer.writeln('   Example: "was a soldier" should be KEPT unless a later line says "was discharged" or similar.');
    buffer.writeln('2. Remove ONLY facts that are clearly replaced by a newer state of the same attribute (e.g. old location replaced by new location).');
    buffer.writeln('3. Remove exact duplicates or near-duplicate phrasings. Keep the clearest phrasing.');
    buffer.writeln('4. Synthesise remaining facts into a coherent, concise paragraph or bullet list.');
    buffer.writeln('5. The compacted content must fit within approximately $targetMaxTokens tokens. Be concise but do not omit un-superseded facts.');
    buffer.writeln('6. In the "keywords" field, list any proper names, titles, or aliases still relevant to the compacted content.');
    buffer.writeln('   Preserve full proper nouns (e.g. "House Strong", "King\'s Landing"). Do NOT decompose compound names.');
    buffer.writeln('');
    buffer.writeln('Respond ONLY with valid JSON in this exact format (no preamble, no markdown, no explanation):');
    buffer.writeln('{');
    buffer.writeln('  "content": "<compacted content here>",');
    buffer.writeln('  "keywords": ["keyword1", "keyword2"]');
    buffer.writeln('}');
    return buffer.toString();
  }
}
