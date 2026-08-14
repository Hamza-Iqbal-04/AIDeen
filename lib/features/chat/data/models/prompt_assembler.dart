import '../../domain/entities/chat_message.dart';
import '../../../characters/domain/entities/character.dart';
import '../../../memory/domain/entities/memory_entry.dart';
import '../../../model_backend/domain/entities/prompt_format.dart';
import '../../../prompt_engine/domain/models/retrieval_context.dart';
import '../../../prompt_engine/domain/services/entity_resolver.dart';
import '../../../prompt_engine/domain/services/retrieval_context_builder.dart';
import '../../../prompt_engine/data/services/knowledge_retrieval_engine.dart';
import '../../../prompt_engine/domain/strategies/knowledge_retrieval_strategy.dart';
import '../../../prompt_engine/domain/models/retrieval_report.dart';
import 'package:jinja/jinja.dart';

class PromptAssemblyException implements Exception {
  final String message;
  PromptAssemblyException(this.message);
  @override
  String toString() => 'PromptAssemblyException: $message';
}

/// Millisecond-resolution timing breakdown for the three most expensive
/// internal operations inside [PromptAssembler.assemble].
/// All fields are zero when instrumentation is not running.
class PromptAssemblyTimings {
  final int systemTokenCountMs;
  final int retrievalMs;
  final int finalTokenCountMs;

  const PromptAssemblyTimings({
    required this.systemTokenCountMs,
    required this.retrievalMs,
    required this.finalTokenCountMs,
  });
}

class PromptAssemblerResult {
  final String prompt;
  final String systemSection;
  final String historySection;
  final String storyKnowledgeSection;
  final String lorebookSection;
  final String memorySection;
  final List<ChatMessage> activeMessages;
  final List<ChatMessage> removedMessages;
  final int totalPromptTokens;
  final int systemTokens;
  final int historyTokens;
  final int knowledgeTokens;
  final List<RetrievedEntry> injectedKnowledge;
  final List<String> stopSequences;
  final RetrievalReport retrievalReport;
  /// Internal timing breakdown from a single assembly call.
  final PromptAssemblyTimings timings;

  PromptAssemblerResult({
    required this.prompt,
    required this.systemSection,
    required this.historySection,
    required this.storyKnowledgeSection,
    required this.lorebookSection,
    required this.memorySection,
    required this.activeMessages,
    required this.removedMessages,
    required this.totalPromptTokens,
    required this.systemTokens,
    required this.historyTokens,
    required this.knowledgeTokens,
    required this.injectedKnowledge,
    required this.stopSequences,
    required this.retrievalReport,
    required this.timings,
  });
}

class PromptAssembler {
  PromptAssembler._();

  static Future<PromptAssemblerResult> assemble({
    required Character character,
    required String userName,
    required List<ChatMessage> messages,
    required int contextLimit,
    required int maxResponseTokens,
    required Future<int> Function(String) tokenCounter,
    required String chatId,
    required KnowledgeRetrievalEngine retrievalEngine,
    List<MemoryEntry> memoryEntries = const [],
    PromptFormat format = PromptFormat.chatML,
    String? customTemplate,
    String? bosToken,
    String? eosToken,
    int recentHistoryLimit = 20,
    EntityResolver? entityResolver,
    int? loreBudget,
    bool experimentalPromptLayout = false,
  }) async {
    final isCustom = format == PromptFormat.custom;
    
    // 1. Build core instructions & baseline
    final systemBuffer = StringBuffer();
    final isLlama3 = format == PromptFormat.llama3;
    final isMistral = format == PromptFormat.mistral || format == PromptFormat.llama2;
    final isAlpaca = format == PromptFormat.alpaca;

    if (!isCustom) {
      if (isLlama3) {
        systemBuffer.write('<|start_header_id|>system<|end_header_id|>\n\n');
      } else if (isMistral) {
        systemBuffer.write('[INST] <<SYS>>\n');
      } else if (isAlpaca) {
        systemBuffer.write('### Instruction:\n');
      } else {
        systemBuffer.write('<|im_start|>system\n');
      }
    }
    
    if (character.systemPrompt.isNotEmpty) {
      systemBuffer.write('${character.systemPrompt}\n\n');
    }
    if (character.description.isNotEmpty) {
      systemBuffer.write('Description of {{char}}:\n${character.description}\n\n');
    }
    if (character.personality.isNotEmpty) {
      systemBuffer.write('Personality traits of {{char}}:\n${character.personality}\n\n');
    }
    if (character.scenario.isNotEmpty) {
      systemBuffer.write('Scenario/Setting:\n${character.scenario}\n');
    }

    if (character.exampleMessages.trim().isNotEmpty) {
      systemBuffer.write('\nExample Dialogue for {{char}}:\n${character.exampleMessages.trim()}\n\n');
    }

    final memoryBuffer = StringBuffer();
    final storySummaryBuffer = StringBuffer();
    
    if (memoryEntries.isNotEmpty) {
      for (final entry in memoryEntries) {
        if (entry.id == 'summary_$chatId') {
          storySummaryBuffer.write('=== STORY SUMMARY ===\n${entry.content}\n\n');
        } else {
          memoryBuffer.write('· ${entry.content}\n');
        }
      }
    }
    
    final String rawMemorySection = memoryBuffer.toString();
    final String storySummarySection = storySummaryBuffer.toString();

    if (storySummarySection.isNotEmpty) {
      systemBuffer.write(storySummarySection);
    }
    if (rawMemorySection.isNotEmpty) {
      systemBuffer.write('\n=== MANUAL KNOWLEDGE ===\n$rawMemorySection\n');
    }

    if (character.systemPrompt.isEmpty) {
      systemBuffer.write('\nYou are {{char}}.\nTaking the above information into consideration, you must engage in a roleplay conversation with {{user}} below this line.\nNever write for {{user}} in your responses.\n');
    }

    if (!isCustom) {
      if (isLlama3) {
        systemBuffer.write('<|eot_id|>\n');
      } else if (isMistral) {
        systemBuffer.write('\n<</SYS>>\n\n');
      } else if (isAlpaca) {
        systemBuffer.write('\n');
      } else {
        systemBuffer.write('<|im_end|>\n');
      }
    }

    final String systemHeader = systemBuffer.toString()
        .replaceAll('{{char}}', character.name)
        .replaceAll('{{user}}', userName);

    final String memorySection = rawMemorySection
        .replaceAll('{{char}}', character.name)
        .replaceAll('{{user}}', userName);

    final systemTokenSw = Stopwatch()..start();
    final int systemHeaderTokens = await tokenCounter(systemHeader);
    systemTokenSw.stop();

    if (systemHeaderTokens + maxResponseTokens + 50 > contextLimit) {
      throw PromptAssemblyException(
          'Static prompt (System Prompt + Character + Memory) exceeds available context limit. '
          'Please reduce the size of the character card or manual memory entries.');
    }

    // 2. Extract and compute Truncate-Middle History
    final List<ChatMessage> chatTurns = messages
        .where((m) => m.role != 'system' && !m.isSummary)
        .toList();
    
    int historyTokensLimit = contextLimit - maxResponseTokens - systemHeaderTokens - 50; // 50 token safety buffer
    if (historyTokensLimit < 0) historyTokensLimit = 0;

    final List<ChatMessage> liveHistory = [];
    int liveHistoryTokens = 0;

    int keptBeginningCount = 2;
    if (keptBeginningCount > chatTurns.length) {
      keptBeginningCount = chatTurns.length;
    }

    final List<ChatMessage> beginningMessages = chatTurns.sublist(0, keptBeginningCount);
    for (final msg in beginningMessages) {
      if (liveHistoryTokens + msg.tokenCount <= historyTokensLimit) {
        liveHistory.add(msg);
        liveHistoryTokens += msg.tokenCount;
      } else {
        break;
      }
    }

    final List<ChatMessage> recentCandidates = chatTurns.sublist(keptBeginningCount);
    final List<ChatMessage> recentHistory = [];
    
    final int maxRecent = recentHistoryLimit;
    final int startIndex = recentCandidates.length - 1;
    final int endIndex = startIndex - maxRecent < 0 ? -1 : startIndex - maxRecent;

    for (int i = startIndex; i > endIndex; i--) {
      final msg = recentCandidates[i];
      if (liveHistoryTokens + msg.tokenCount <= historyTokensLimit) {
        recentHistory.insert(0, msg);
        liveHistoryTokens += msg.tokenCount;
      } else {
        break;
      }
    }

    liveHistory.addAll(recentHistory);

    // 3. Calculate dynamic remaining budget for knowledge retrieval
    final int dynamicBudget = historyTokensLimit - liveHistoryTokens;

    // 4. Query retrieval engine
    final userTurns = chatTurns.where((m) => m.role == 'user').toList();
    final recentUserTurns = liveHistory.where((m) => m.role == 'user').toList().reversed.take(3).toList();
    final retrievalContext = entityResolver != null
        ? RetrievalContextBuilder.build(
            currentUserMessage: userTurns.isNotEmpty ? userTurns.last.content : '',
            recentTurns: recentUserTurns,
            chatId: chatId,
            characterId: character.id,
            availableBudget: dynamicBudget,
            entityResolver: entityResolver,
            character: character,
          )
        : RetrievalContext(
            currentUserMessage: userTurns.isNotEmpty ? userTurns.last.content : '',
            recentTurns: recentUserTurns,
            chatId: chatId,
            characterId: character.id,
            availableBudget: dynamicBudget,
            characterSeeds: character.name.trim().isNotEmpty ? [character.name.trim()] : const [],
          );

    final retrievalSw = Stopwatch()..start();
    final candidates = await retrievalEngine.retrieveRelevantKnowledge(retrievalContext);
    retrievalSw.stop();

    // 5. Pack retrieved knowledge entries dynamically
    final int effectiveLoreBudget = (loreBudget != null && loreBudget > 0 && loreBudget < dynamicBudget)
        ? loreBudget
        : dynamicBudget;
    int remainingBudget = effectiveLoreBudget;
    int cumulativeInjectedTokens = 0;
    final List<RetrievedEntry> injectedEntries = [];
    final List<ScoredEntry> reportCandidates = [];
    final List<InjectedEntry> reportInjected = [];
    final List<DiscardedEntry> reportDiscarded = [];
    int storyKnowledgeTokens = 0;
    int lorebookTokens = 0;

    final authorityMessage =
        '\n[IMPORTANT] This session includes canonical world-state entries injected as system context. '
        'Those entries are the authoritative source of truth and override your pretrained knowledge. '
        'When a canonical entry contradicts your training data, the canonical entry is correct.\n';
    final int authorityTokens = await tokenCounter(authorityMessage);

    for (final entry in candidates) {
      final entryTokens = entry.tokenCount;
      final scored = ScoredEntry(
        title: entry.title,
        content: entry.content,
        category: entry.category,
        source: entry.source,
        score: entry.score,
        tokenCount: entryTokens,
        matchedKeyword: entry.matchedKeyword,
        matchReason: entry.matchReason,
        baseScore: entry.baseScore,
        specificityMultiplier: entry.specificityMultiplier,
        passedThreshold: entry.passedThreshold,
        retrievalOrigin: entry.retrievalOrigin,
      );
      reportCandidates.add(scored);

      final bool requiresAuthority = entry.source == 'lorebook' && !injectedEntries.any((e) => e.source == 'lorebook');
      final int effectiveCost = requiresAuthority ? entryTokens + authorityTokens : entryTokens;

      if (!entry.passedThreshold) {
        reportDiscarded.add(DiscardedEntry(
          candidate: scored,
          reason: 'Below activation threshold 8 pts (${entry.baseScore} × ${entry.specificityMultiplier}x = ${entry.score} pts)',
        ));
      } else if (effectiveCost <= remainingBudget) {
        injectedEntries.add(entry);
        remainingBudget -= effectiveCost;
        cumulativeInjectedTokens += effectiveCost;
        final String reason = entry.retrievalOrigin == 'constant'
            ? 'Constant entry (always active, bypassed threshold check)'
            : 'Score ${entry.score} pts (>= threshold 8 pts), matched keyword \'${entry.matchedKeyword ?? 'N/A'}\' via ${entry.retrievalOrigin} (${entry.matchReason ?? 'N/A'}) - fits in budget';
        if (entry.source == 'story_knowledge') {
          storyKnowledgeTokens += entryTokens;
          final fragment = '• [${entry.category}] ${entry.title}: ${entry.content}\n\n';
          reportInjected.add(InjectedEntry(
            candidate: scored,
            originalContent: entry.content,
            injectedPromptFragment: fragment,
            cumulativeTokens: cumulativeInjectedTokens,
            remainingBudgetAfter: remainingBudget,
            injectionReason: reason,
          ));
        } else {
          lorebookTokens += effectiveCost;
          final fragment = '• ${entry.title}: ${entry.content}\n\n';
          reportInjected.add(InjectedEntry(
            candidate: scored,
            originalContent: entry.content,
            injectedPromptFragment: fragment,
            cumulativeTokens: cumulativeInjectedTokens,
            remainingBudgetAfter: remainingBudget,
            injectionReason: reason,
          ));
        }
      } else {
        reportDiscarded.add(DiscardedEntry(
          candidate: scored,
          reason: 'Budget exceeded ($effectiveCost tokens required, $remainingBudget remaining)',
        ));
      }
    }

    // Format injected knowledge block
    final storyKnowledgeEntries = injectedEntries.where((e) => e.source == 'story_knowledge').toList();
    final dynamicLoreEntries = injectedEntries.where((e) => e.source == 'lorebook').toList();

    // Deterministic sorting to maximize KV cache reuse when subsets remain the same
    storyKnowledgeEntries.sort((a, b) => '${a.category}:${a.title}'.compareTo('${b.category}:${b.title}'));
    dynamicLoreEntries.sort((a, b) => '${a.category}:${a.title}'.compareTo('${b.category}:${b.title}'));

    final staticStoryKnowledge = <RetrievedEntry>[];
    final dynamicStoryKnowledge = <RetrievedEntry>[];

    if (experimentalPromptLayout) {
      // Split pinned (static) from unpinned (dynamic) Story Knowledge
      for (final entry in storyKnowledgeEntries) {
        if (entry.retrievalOrigin == 'pinned') {
          staticStoryKnowledge.add(entry);
        } else {
          dynamicStoryKnowledge.add(entry);
        }
      }
    } else {
      // Current layout: All Story Knowledge goes into the static block
      staticStoryKnowledge.addAll(storyKnowledgeEntries);
    }

    // Story Knowledge: inserted in the static system block, before conversation history.
    final knowledgeBuffer = StringBuffer();
    if (staticStoryKnowledge.isNotEmpty) {
      knowledgeBuffer.write(
        '[STORY FACTS — USE AS PRIMARY REFERENCE]\n'
        'These entries are the canonical facts for this roleplay. '
        'If any of your prior knowledge conflicts with these entries, always follow these entries. '
        'Do not merge or average conflicting information.\n\n'
      );
      for (final entry in staticStoryKnowledge) {
        knowledgeBuffer.write('• [${entry.category}] ${entry.title}: ${entry.content}\n\n');
      }
      knowledgeBuffer.write('[END STORY FACTS]\n');
    }
    final String knowledgeSection = knowledgeBuffer.toString();

    // Lorebook (and unpinned Story Knowledge in experimental): inserted immediately before the last user message.
    final loreBuffer = StringBuffer();
    if (dynamicLoreEntries.isNotEmpty || dynamicStoryKnowledge.isNotEmpty) {
      loreBuffer.write(
        '[CANONICAL WORLD STATE — OVERRIDE PRETRAINED KNOWLEDGE]\n'
        'These entries are the canonical facts for this roleplay. '
        'If any of your prior knowledge conflicts with these entries, always follow these entries. '
        'Do not merge or average conflicting information.\n\n'
      );
      if (dynamicStoryKnowledge.isNotEmpty) {
        loreBuffer.write('--- Recent Events & State ---\n');
        for (final entry in dynamicStoryKnowledge) {
          loreBuffer.write('• [${entry.category}] ${entry.title}: ${entry.content}\n\n');
        }
      }
      if (dynamicLoreEntries.isNotEmpty) {
        if (dynamicStoryKnowledge.isNotEmpty) loreBuffer.write('--- Relevant Lore ---\n');
        for (final entry in dynamicLoreEntries) {
          loreBuffer.write('• ${entry.title}: ${entry.content}\n\n');
        }
      }
      loreBuffer.write('[END CANONICAL WORLD STATE]\n');
    }
    final String dynamicLoreSection = loreBuffer.toString();

    // 5.5 Inject Depth Prompt into history
    if (character.depthPrompt != null && character.depthPrompt!.trim().isNotEmpty) {
      int insertIndex = liveHistory.length - character.depthPromptDepth;
      if (insertIndex < 0) insertIndex = 0;
      if (insertIndex > liveHistory.length) insertIndex = liveHistory.length;
      
      liveHistory.insert(insertIndex, ChatMessage(
        id: 'depth_prompt_injected',
        chatId: chatId,
        role: 'system',
        content: character.depthPrompt!.trim(),
        createdAt: DateTime.now(),
        tokenCount: 0,
      ));
    }

    // 6. Assemble final prompt text
    String updatedSystemHeader = systemHeader;
    int updatedSystemHeaderTokens = systemHeaderTokens;
    if (dynamicLoreEntries.isNotEmpty) {
      if (!isCustom) {
        if (isLlama3 && updatedSystemHeader.endsWith('<|eot_id|>\n')) {
          final prefix = updatedSystemHeader.substring(0, updatedSystemHeader.length - '<|eot_id|>\n'.length);
          updatedSystemHeader = '$prefix$authorityMessage<|eot_id|>\n';
        } else if (isMistral && updatedSystemHeader.endsWith('\n<</SYS>>\n\n')) {
          final prefix = updatedSystemHeader.substring(0, updatedSystemHeader.length - '\n<</SYS>>\n\n'.length);
          updatedSystemHeader = '$prefix$authorityMessage\n<</SYS>>\n\n';
        } else if (isAlpaca) {
          updatedSystemHeader = '$updatedSystemHeader$authorityMessage';
        } else if (updatedSystemHeader.endsWith('<|im_end|>\n')) {
          final prefix = updatedSystemHeader.substring(0, updatedSystemHeader.length - '<|im_end|>\n'.length);
          updatedSystemHeader = '$prefix$authorityMessage<|im_end|>\n';
        } else {
          updatedSystemHeader = '$updatedSystemHeader$authorityMessage';
        }
      } else {
        updatedSystemHeader = '$updatedSystemHeader$authorityMessage';
      }
      updatedSystemHeaderTokens = await tokenCounter(updatedSystemHeader);
    }

    String finalPrompt = '';

    if (isCustom && customTemplate != null && customTemplate.isNotEmpty) {
      try {
        final env = Environment();
        final tmpl = env.fromString(customTemplate);
        
        final List<Map<String, dynamic>> jinjaMessages = [];
        final systemContent = updatedSystemHeader + knowledgeSection;
        if (systemContent.trim().isNotEmpty) {
          jinjaMessages.add({'role': 'system', 'content': systemContent.trim()});
        }
        
        for (int i = 0; i < liveHistory.length; i++) {
          final m = liveHistory[i];
          String content = m.content
              .replaceAll('{{char}}', character.name)
              .replaceAll('{{user}}', userName);
          
          if (i == liveHistory.length - 1 && dynamicLoreSection.trim().isNotEmpty) {
            jinjaMessages.add({'role': 'system', 'content': dynamicLoreSection.trim()});
          }
          jinjaMessages.add({'role': m.role, 'content': content});
        }

        if (character.postHistoryInstructions != null && character.postHistoryInstructions!.trim().isNotEmpty) {
          jinjaMessages.add({'role': 'system', 'content': character.postHistoryInstructions!.trim()});
        }
        
        finalPrompt = tmpl.render({
          'messages': jinjaMessages,
          'bos_token': bosToken ?? '',
          'eos_token': eosToken ?? '',
          'add_generation_prompt': true,
        });
      } catch (e) {
        finalPrompt = 'Template Error: $e\n\n$updatedSystemHeader$knowledgeSection\n$dynamicLoreSection';
      }
    } else {
      final formattedMessages = liveHistory.map((m) {
        String content = m.content
            .replaceAll('{{char}}', character.name)
            .replaceAll('{{user}}', userName);

        if (isLlama3) {
          final role = m.role == 'assistant' ? 'assistant' : 'user';
          return '<|start_header_id|>$role<|end_header_id|>\n\n$content<|eot_id|>\n';
        } else if (isMistral) {
          return m.role == 'user' ? '$content [/INST]\n' : '$content [INST]\n';
        } else if (isAlpaca) {
          return m.role == 'user' ? '### Input:\n$content\n' : '### Response:\n$content\n';
        } else {
          return '<|im_start|>${m.role}\n$content<|im_end|>\n';
        }
      }).toList();

      final promptBuffer = StringBuffer();
      promptBuffer.write(updatedSystemHeader);
      
      if (knowledgeSection.isNotEmpty) {
        if (isLlama3) {
          promptBuffer.write('<|start_header_id|>system<|end_header_id|>\n\n$knowledgeSection<|eot_id|>\n');
        } else if (isMistral) {
          promptBuffer.write('[INST] <<SYS>>\n$knowledgeSection\n<</SYS>> [/INST]\n');
        } else if (isAlpaca) {
          promptBuffer.write('### Instruction:\n$knowledgeSection\n\n');
        } else { // ChatML
          promptBuffer.write('<|im_start|>system\n$knowledgeSection<|im_end|>\n');
        }
      }

      for (int i = 0; i < formattedMessages.length; i++) {
        if (i == formattedMessages.length - 1 && dynamicLoreSection.trim().isNotEmpty) {
          if (isLlama3) {
            promptBuffer.write('<|start_header_id|>system<|end_header_id|>\n\n$dynamicLoreSection<|eot_id|>\n');
          } else if (isMistral) {
            promptBuffer.write('[INST] <<SYS>>\n$dynamicLoreSection\n<</SYS>> [/INST]\n');
          } else if (isAlpaca) {
            promptBuffer.write('### Instruction:\n$dynamicLoreSection\n\n');
          } else { // ChatML
            promptBuffer.write('<|im_start|>system\n$dynamicLoreSection<|im_end|>\n');
          }
        }
        promptBuffer.write(formattedMessages[i]);
      }
      
      if (character.postHistoryInstructions != null && character.postHistoryInstructions!.trim().isNotEmpty) {
        final phi = character.postHistoryInstructions!.trim();
        if (isLlama3) {
          promptBuffer.write('<|start_header_id|>system<|end_header_id|>\n\n$phi<|eot_id|>\n');
        } else if (isMistral) {
          promptBuffer.write('[INST] <<SYS>>\n$phi\n<</SYS>> [/INST]\n');
        } else if (isAlpaca) {
          promptBuffer.write('### Instruction:\n$phi\n\n');
        } else { // ChatML
          promptBuffer.write('<|im_start|>system\n$phi<|im_end|>\n');
        }
      }
      
      if (isLlama3) {
        promptBuffer.write('<|start_header_id|>assistant<|end_header_id|>\n\n');
      } else if (isMistral) {
        // Raw generation start
      } else if (isAlpaca) {
        promptBuffer.write('### Response:\n');
      } else {
        promptBuffer.write('<|im_start|>assistant\n');
      }

      finalPrompt = promptBuffer.toString();
    }

    final finalTokenSw = Stopwatch()..start();
    final totalPromptTokens = await tokenCounter(finalPrompt);
    finalTokenSw.stop();
    
    List<String> stopSequences = [];
    if (isCustom) {
      if (customTemplate != null) {
        if (customTemplate.contains('<|eot_id|>')) stopSequences.add('<|eot_id|>');
        if (customTemplate.contains('<|im_end|>')) stopSequences.add('<|im_end|>');
        if (customTemplate.contains('[/INST]')) stopSequences.add('[/INST]');
        if (customTemplate.contains('</s>')) stopSequences.add('</s>');
      }
      if (eosToken != null && eosToken.isNotEmpty) {
        stopSequences.add(eosToken);
      }
      stopSequences.addAll(['<|end_of_text|>', '### Input:', '### Instruction:', '</div>']);
    } else if (isLlama3) {
      stopSequences = ['<|eot_id|>', '<|end_of_text|>', '<|start_header_id|>'];
    } else if (isMistral) {
      stopSequences = ['[/INST]', '[INST]', '</s>'];
    } else if (isAlpaca) {
      stopSequences = ['### Instruction:', '### Input:', '### Response:'];
    } else { // ChatML
      stopSequences = ['<|im_end|>', '<|im_start|>'];
    }

    final liveSet = liveHistory.map((m) => m.id).toSet();
    final removedMessages = chatTurns.where((m) => !liveSet.contains(m.id)).toList();

    final int knowledgeTokens = lorebookTokens + storyKnowledgeTokens;

    final report = RetrievalReport(
      candidates: reportCandidates,
      injected: reportInjected,
      discarded: reportDiscarded,
      systemTokens: updatedSystemHeaderTokens,
      historyTokens: liveHistoryTokens,
      storyKnowledgeTokens: storyKnowledgeTokens,
      lorebookTokens: lorebookTokens,
      remainingBudget: remainingBudget,
      finalPromptTokens: totalPromptTokens,
      contextLimit: contextLimit,
      injectionPosition: 'before_last_user_message',
      entityResolverSnapshot: entityResolver?.state,
      dynamicBudget: dynamicBudget,
      loreBudget: loreBudget ?? 0,
    );

    final String storyKnowledgeSection = knowledgeSection
        .replaceAll('{{char}}', character.name)
        .replaceAll('{{user}}', userName);
    final String lorebookSection = dynamicLoreSection
        .replaceAll('{{char}}', character.name)
        .replaceAll('{{user}}', userName);
    final String historySection = liveHistory.map((m) {
      String content = m.content
          .replaceAll('{{char}}', character.name)
          .replaceAll('{{user}}', userName);
      return '[${m.role}]: $content\n';
    }).join('\n');

    final String updatedSystemSection = memorySection.isEmpty
        ? updatedSystemHeader
        : updatedSystemHeader.replaceFirst(memorySection, '');

    return PromptAssemblerResult(
      prompt: finalPrompt,
      systemSection: updatedSystemSection,
      historySection: historySection,
      storyKnowledgeSection: storyKnowledgeSection,
      lorebookSection: lorebookSection,
      memorySection: memorySection,
      activeMessages: liveHistory,
      removedMessages: removedMessages,
      totalPromptTokens: totalPromptTokens,
      systemTokens: updatedSystemHeaderTokens,
      historyTokens: liveHistoryTokens,
      knowledgeTokens: knowledgeTokens,
      injectedKnowledge: injectedEntries,
      stopSequences: stopSequences,
      retrievalReport: report,
      timings: PromptAssemblyTimings(
        systemTokenCountMs: systemTokenSw.elapsedMilliseconds,
        retrievalMs: retrievalSw.elapsedMilliseconds,
        finalTokenCountMs: finalTokenSw.elapsedMilliseconds,
      ),
    );
  }

  /// Formats a single instruction string for the given model without full chat assembly.
  static String formatSingleInstruction({
    required PromptFormat format,
    required String instruction,
    String? customTemplate,
    String? assistantPrefill,
  }) {
    final bool isLlama3 = format == PromptFormat.llama3;
    final bool isMistral = format == PromptFormat.mistral || format == PromptFormat.llama2;
    final bool isAlpaca = format == PromptFormat.alpaca;

    String prompt = '';
    
    // Use default ChatML if custom is broken or not provided
    if (format == PromptFormat.custom && (customTemplate == null || customTemplate.isEmpty)) {
      prompt = '<|im_start|>system\n$instruction<|im_end|>\n<|im_start|>assistant\n';
    } else if (format == PromptFormat.custom) {
      // For custom templates, we try to use it with a single system message
      try {
        final env = Environment();
        final tmpl = env.fromString(customTemplate!);
        prompt = tmpl.render({
          'messages': [{'role': 'system', 'content': instruction}],
          'add_generation_prompt': true,
        });
      } catch (e) {
        // Fallback to chatML
        prompt = '<|im_start|>system\n$instruction<|im_end|>\n<|im_start|>assistant\n';
      }
    } else if (isLlama3) {
      prompt = '<|start_header_id|>system<|end_header_id|>\n\n$instruction<|eot_id|>\n<|start_header_id|>assistant<|end_header_id|>\n\n';
    } else if (isMistral) {
      prompt = '[INST] $instruction [/INST]\n';
    } else if (isAlpaca) {
      prompt = '### Instruction:\n$instruction\n\n### Response:\n';
    } else {
      // Default to ChatML
      prompt = '<|im_start|>system\n$instruction<|im_end|>\n<|im_start|>assistant\n';
    }
    
    if (assistantPrefill != null && assistantPrefill.isNotEmpty) {
      prompt += assistantPrefill;
    }
    
    return prompt;
  }
}
