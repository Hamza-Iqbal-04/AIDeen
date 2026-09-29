import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../model_backend/domain/entities/inference_audit_data.dart';
import '../../../../database/app_database.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../data/datasources/chat_local_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../data/models/prompt_assembler.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../model_backend/domain/repositories/model_repository.dart';
import '../../../memory/presentation/providers/memory_providers.dart';
import '../../../story_knowledge/domain/entities/story_knowledge_result.dart';
import '../../../memory/domain/entities/memory_entry.dart';
import '../../../model_backend/domain/entities/prompt_format.dart';
import '../../../session_stats/domain/entities/session_statistics.dart';
import '../../../session_stats/presentation/providers/session_stats_providers.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import '../../../prompt_engine/presentation/providers/prompt_engine_providers.dart';
import '../../../story_knowledge/presentation/providers/story_knowledge_providers.dart';
import '../../../lorebook/presentation/providers/lorebook_providers.dart';
import '../../../lorebook/domain/entities/lore_entry.dart';
import '../../../prompt_engine/domain/services/entity_resolver.dart';
import '../../../prompt_engine/presentation/providers/last_retrieval_report_provider.dart';
import '../../../prompt_engine/domain/models/generation_snapshot.dart';
import '../../../prompt_engine/presentation/providers/generation_snapshot_provider.dart';
import '../../../prompt_engine/domain/services/citation_verifier.dart';
import '../../../settings/presentation/providers/debug_mode_provider.dart';
import 'last_generation_timings_provider.dart';
import '../../../voice/presentation/providers/voice_providers.dart';
import '../../../voice/domain/utils/speech_chunk_accumulator.dart';
import '../../../voice/utils/voice_logger.dart';

final ttsDiagnosticLogsProvider = StateProvider<String>((ref) => '');

final chatLocalDatasourceProvider = Provider<ChatLocalDatasource>((ref) {
  final db = ref.watch(databaseProvider);
  return ChatLocalDatasource(db);
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final chatLocal = ref.watch(chatLocalDatasourceProvider);
  return ChatRepositoryImpl(
    chatLocalDatasource: chatLocal,
  );
});

/// List of all active chat sessions
final chatListProvider = FutureProvider<List<ChatSession>>((ref) async {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.getChats();
});

// ---------------------------------------------------------------------------
// Timing accumulator — one instance per generation, reset each turn.
// ---------------------------------------------------------------------------
class _GenerationTimings {
  // Pre-generation stages
  int userTokenMs = 0;
  int loadChatMs = 0;
  int ensureTokensMs = 0;
  int ensureTokensMsgsProcessed = 0;
  int ensureTokensTokenizeCalls = 0;
  int ensureTokensDbWrites = 0;
  int loadCharacterMs = 0;
  int loadMemoriesMs = 0;
  int loadLorebooksMs = 0;
  int lorebookCount = 0;
  int loreEntryCount = 0;
  int buildEntityIndexMs = 0;
  int entityResolverMs = 0;
  int eosTokenMs = 0;
  // Assembly sub-timings (pulled from PromptAssemblyTimings)
  int assemblyTotalMs = 0;
  int systemTokenCountMs = 0;
  int retrievalMs = 0;
  int finalTokenCountMs = 0;
  // Model generation
  double timeToFirstToken = 0.0;
  double generationDurationS = 0.0;
  // Post-generation
  int saveResponseMs = 0;
}

/// Notifier representing the active messages list within a single chat session
class ChatSessionNotifier extends StateNotifier<List<ChatMessage>> {
  final ChatRepository _repository;
  final Ref _ref;
  final String chatId;
  StreamSubscription<String>? _generationSubscription;
  TtsStreamingSession? _activeTtsSession;
  SpeechChunkAccumulator? _activeTtsAccumulator;
  final EntityResolver _entityResolver = EntityResolver();

  /// Timing data accumulated throughout the current generation turn.
  _GenerationTimings? _currentTimings;

  /// Master wall-clock stopwatch covering the entire generation pipeline.
  final Stopwatch _totalSw = Stopwatch();

  /// Stopwatch covering only the model-generation phase (TTFT → last token).
  final Stopwatch _generationSw = Stopwatch();

  EntityResolver get entityResolver => _entityResolver;

  ChatSessionNotifier(this._repository, this._ref, this.chatId) : super([]) {
    VoiceLogger.onLog = (message) {
      try {
        _ref.read(ttsDiagnosticLogsProvider.notifier).state += '$message\n';
      } catch (_) {}
    };
    _loadMessages();
  }

  Future<void> _appLog(String message) async {
    developer.log(message);
    final idx = state.indexWhere((m) => m.id == 'debug-log-transient');
    if (idx == -1) {
      state = [
        ...state,
        ChatMessage(
          id: 'debug-log-transient',
          chatId: chatId,
          role: 'system',
          content: '=== AUDIT LOG ===\n$message',
          tokenCount: 0,
          createdAt: DateTime.now(),
        ),
      ];
    } else {
      state = state.map((m) {
        if (m.id == 'debug-log-transient') {
          return m.copyWith(content: '${m.content}\n\n$message');
        }
        return m;
      }).toList();
    }
  }

  Future<void> deleteMessage(String messageId) async {
    await _repository.deleteMessage(messageId);
    state = state.where((m) => m.id != messageId).toList();
    final currentCitations = _ref.read(chatCitationsProvider(chatId));
    _ref.read(chatCitationsProvider(chatId).notifier).state =
        currentCitations.where((c) => c.messageId != messageId).toList();
  }

  Future<void> editMessage(String messageId, String newContent) async {
    final messageIndex = state.indexWhere((m) => m.id == messageId);
    if (messageIndex == -1) return;

    final updatedMessage = state[messageIndex].copyWith(content: newContent);
    await _repository.updateMessage(updatedMessage);

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == messageIndex) updatedMessage else state[i],
    ];
  }

  Future<void> updateSessionStats() async {
    final snapshot = _ref.read(generationSnapshotProvider(chatId));
    final totalHistory = state
        .where((m) => m.role != 'system' && !m.isSummary)
        .toList();
    final modelRepo = _ref.read(modelRepositoryProvider);

    if (snapshot != null) {
      final preGenStats = SessionStatistics(
        modelName: snapshot.modelName,
        quantization: modelRepo.activeModel?.quantization ?? 'N/A',
        contextLimit: snapshot.contextSize,
        promptTokens: snapshot.totalPromptTokens,
        systemTokens: snapshot.systemTokens,
        historyTokens: snapshot.historyTokens,
        knowledgeTokens: snapshot.knowledgeTokens,
        memoryTokens: snapshot.memoryTokens,
        activeLoreEntries: snapshot.injectedKnowledge.length,
        totalMessages: totalHistory.length,
        liveMessages: snapshot.assemblerResult.activeMessages.length,
        truncatedMessages:
            totalHistory.length -
            snapshot.assemblerResult.activeMessages.length,
      );
      _ref
          .read(sessionStatsProvider.notifier)
          .updatePreGenerationStats(preGenStats);
    } else {
      final chatDefaults = _ref.read(chatDefaultsProvider);
      final settings = _ref.read(modelSettingsProvider);
      final int limit = chatDefaults.recentHistoryLimit;
      final int liveCount = limit > 0 && totalHistory.length > limit
          ? limit
          : totalHistory.length;
      final liveMessagesList = totalHistory
          .skip(totalHistory.length - liveCount)
          .toList();
      final int historyTokensSum = liveMessagesList.fold<int>(
        0,
        (sum, m) => sum + m.tokenCount,
      );

      final preGenStats = SessionStatistics(
        modelName: modelRepo.activeModel?.name ?? 'None',
        quantization: modelRepo.activeModel?.quantization ?? 'N/A',
        contextLimit: settings.contextSize,
        promptTokens: historyTokensSum,
        systemTokens: 0,
        historyTokens: historyTokensSum,
        knowledgeTokens: 0,
        memoryTokens: 0,
        activeLoreEntries: 0,
        totalMessages: totalHistory.length,
        liveMessages: liveCount,
        truncatedMessages: totalHistory.length - liveCount,
      );
      _ref
          .read(sessionStatsProvider.notifier)
          .updatePreGenerationStats(preGenStats);
    }
  }

  Future<void> _loadMessages() async {
    try {
      final list = await _repository.getMessages(chatId);
      state = list;
      final citations = await _repository.getCitations(chatId);
      _ref.read(chatCitationsProvider(chatId).notifier).state = citations;
    } catch (e, stack) {
      developer.log('Error loading messages: $e\n$stack');
    }
  }

  /// Sends a new message from the user, then triggers background model inference and streams the response
  Future<void> sendMessage(String text) async {
    if (_ref.read(isGeneratingProvider))
      throw Exception('Assistant is already generating a response.');

    final now = DateTime.now();
    final modelRepo = _ref.read(modelRepositoryProvider);

    if (!modelRepo.isLoaded) {
      throw Exception(
        'No GGUF model is loaded. Please load a model in Settings first.',
      );
    }

    // Initialise timing accumulator and start the master stopwatch.
    _currentTimings = _GenerationTimings();
    _totalSw.reset();
    _totalSw.start();

    // 1. Create and save user message
    final userMsg = ChatMessage(
      id: const Uuid().v4(),
      chatId: chatId,
      role: 'user',
      content: text,
      tokenCount: 0, // Will be updated
      createdAt: now,
    );
    await _repository.saveMessage(userMsg);
    state = [...state, userMsg];

    // Calculate user message tokens and wait
    final userTokenSw = Stopwatch()..start();
    await _calculateMessageTokens(userMsg);
    _currentTimings!.userTokenMs = userTokenSw.elapsedMilliseconds;

    await _generateResponse();
  }

  Future<void> regenerateFrom(String messageId) async {
    if (_ref.read(isGeneratingProvider))
      throw Exception('Assistant is already generating a response.');

    final index = state.indexWhere((m) => m.id == messageId);
    if (index == -1) return;

    final msg = state[index];
    final bool isUser = msg.role == 'user';
    final int deleteStartIndex = isUser ? index + 1 : index;

    if (deleteStartIndex < state.length) {
      final toDelete = state.sublist(deleteStartIndex);
      for (final m in toDelete) {
        await _repository.deleteMessage(m.id);
      }
      state = state.sublist(0, deleteStartIndex);
    }

    // Initialise timing accumulator for regeneration path (no user-token step).
    _currentTimings ??= _GenerationTimings();
    _totalSw.reset();
    _totalSw.start();

    await _generateResponse();
  }

  Future<void> _generateResponse() async {
    final modelRepo = _ref.read(modelRepositoryProvider);
    if (!modelRepo.isLoaded) {
      throw Exception(
        'No GGUF model is loaded. Please load a model in Settings first.',
      );
    }

    // Reusable one-shot stopwatch — reset before every stage measurement.
    final sw = Stopwatch();
    final timingsRef = _currentTimings!;

    // Clear previous turn's transient audit log for clean instrumentation pass
    state = state.where((m) => m.id != 'debug-log-transient').toList();
    _ref.read(ttsDiagnosticLogsProvider.notifier).state = '';

    sw.reset();
    sw.start();
    final chatSession = await _repository.getChatById(chatId);
    timingsRef.loadChatMs = sw.elapsedMilliseconds;
    if (chatSession == null) return;

    sw.reset();
    sw.start();
    final tokenStats = await _ensureMessageTokensCalculated();
    timingsRef.ensureTokensMs = sw.elapsedMilliseconds;
    timingsRef.ensureTokensMsgsProcessed = tokenStats.processed;
    timingsRef.ensureTokensTokenizeCalls = tokenStats.tokenizeCalls;
    timingsRef.ensureTokensDbWrites = tokenStats.dbWrites;

    sw.reset();
    sw.start();
    final profileRepo = _ref.read(assistantProfileRepositoryProvider);
    final profile = await profileRepo.getProfile();
    timingsRef.loadCharacterMs = sw.elapsedMilliseconds;
    

    final settings = _ref.read(modelSettingsProvider);
    final sampling = _ref.read(samplingParamsProvider);

    sw.reset();
    sw.start();
    final memoryRepo = _ref.read(memoryRepositoryProvider);
    final memoryEntries = await memoryRepo.getMemories(chatId);
    timingsRef.loadMemoriesMs = sw.elapsedMilliseconds;

    // Set generation running state
    _ref.read(isGeneratingProvider.notifier).state = true;

    final chatDefaults = _ref.read(chatDefaultsProvider);
    try {
      // ── Load lorebooks ────────────────────────────────────────────────────
      sw.reset();
      sw.start();
      final loreRepo = _ref.read(lorebookRepositoryProvider);
      final books = await loreRepo.getLorebooks(characterId: profile.id);
      final List<LoreEntry> loreEntries = [];
      for (final book in books) {
        if (!book.enabled) continue;
        final entries = await loreRepo.getLoreEntries(book.id);
        loreEntries.addAll(entries);
      }
      timingsRef.loadLorebooksMs = sw.elapsedMilliseconds;
      timingsRef.lorebookCount = books.where((b) => b.enabled).length;
      timingsRef.loreEntryCount = loreEntries.length;

      // ── Build entity index from lore data ────────────────────────────────
      sw.reset();
      sw.start();
      final Map<String, String> index = {};
      final Map<String, int> df = {};
      int activeLoreCount = 0;
      for (final entry in loreEntries) {
        if (!entry.enabled || entry.title.trim().isEmpty) continue;
        activeLoreCount++;
        index[entry.title.trim().toLowerCase()] = entry.title.trim();
        final Set<String> uniqueKeywords = {};
        for (final kw in entry.keywords) {
          final trimmed = kw.trim().toLowerCase();
          if (trimmed.isNotEmpty && trimmed.length > 1) {
            uniqueKeywords.add(trimmed);
          }
        }
        for (final kw in entry.secondaryKeywords) {
          final trimmed = kw.trim().toLowerCase();
          if (trimmed.isNotEmpty && trimmed.length > 1) {
            uniqueKeywords.add(trimmed);
          }
        }
        for (final kw in uniqueKeywords) {
          df[kw] = (df[kw] ?? 0) + 1;
        }
      }
      if (profile.displayName.trim().isNotEmpty) {
        index[profile.displayName.trim().toLowerCase()] = '__character__';
      }
      _entityResolver.setEntityIndex(index);
      _entityResolver.setKeywordStatistics(df, activeLoreCount);
      timingsRef.buildEntityIndexMs = sw.elapsedMilliseconds;

      // ── Entity resolver pre-retrieval update ─────────────────────────────
      sw.reset();
      sw.start();
      final lastUserMsg = state.lastWhere(
        (m) => m.role == 'user',
        orElse: () => state.isNotEmpty
            ? state.last
            : ChatMessage(
                id: '',
                chatId: '',
                role: '',
                content: '',
                tokenCount: 0,
                createdAt: DateTime.now(),
              ),
      );
      _entityResolver.updatePreRetrieval(
        lastUserMsg.content,
        chatDefaults.entityTtl,
      );
      timingsRef.entityResolverMs = sw.elapsedMilliseconds;
    } catch (_) {}

    try {
      // 3. Assemble Prompt
      final activeFormat =
          modelRepo.activeModel?.promptFormatOverride ??
          modelRepo.activeModel?.detectedFormat ??
          PromptFormat.chatML;

      // Attempt to guess correct token literals for Jinja context if format is Custom
      String bosToken = '';
      // Fetch the real EOS token from the model's GGUF metadata
      sw.reset();
      sw.start();
      String eosToken = await modelRepo.getEosToken();

      try {
        final rawMetadata = await modelRepo.getRawMetadata();
        final rawEos = rawMetadata['tokenizer.ggml.eos_token'];
        _appLog(
          'Raw GGUF eos_token metadata value: $rawEos (Type: ${rawEos.runtimeType})\nResolved EOS string: "$eosToken"',
        );
      } catch (_) {}

      timingsRef.eosTokenMs = sw.elapsedMilliseconds;
      // Fallback: guess from detected format if metadata lookup is empty
      if (eosToken.isEmpty) {
        final baseFormat =
            modelRepo.activeModel?.detectedFormat ?? PromptFormat.chatML;
        switch (baseFormat) {
          case PromptFormat.llama3:
            bosToken = '<|begin_of_text|>';
            eosToken = '<|eot_id|>';
            break;
          case PromptFormat.chatML:
            eosToken = '<|im_end|>';
            break;
          case PromptFormat.mistral:
          case PromptFormat.llama2:
          case PromptFormat.alpaca:
            bosToken = '<s>';
            eosToken = '</s>';
            break;
          default:
            eosToken = '';
        }
      }

      final chatDefaults = _ref.read(chatDefaultsProvider);

      // Greedily apply memory budget from settings
      final List<MemoryEntry> budgetedMemory = [];
      int currentMemoryTokens = 0;
      for (final entry in memoryEntries) {
        if (currentMemoryTokens + entry.tokenCount <=
            chatDefaults.memoryBudget) {
          budgetedMemory.add(entry);
          currentMemoryTokens += entry.tokenCount;
        }
      }

      // The assistant takes priority. If SK is running, it will be preempted.

      final retrievalEngine = _ref.read(knowledgeRetrievalEngineProvider);

      sw.reset();
      sw.start();
      final assemblerResult = await PromptAssembler.assemble(
        profile: profile,
        userName: chatSession.userName,
        format: activeFormat,
        customTemplate: modelRepo.activeModel?.customPromptTemplate,
        bosToken: bosToken,
        eosToken: eosToken,
        messages: state,
        contextLimit: settings.contextSize,
        maxResponseTokens: settings.contextSize ~/ 4,
        tokenCounter: (str) => modelRepo.countTokens(str),
        chatId: chatId,
        retrievalEngine: retrievalEngine,
        memoryEntries: budgetedMemory,
        recentHistoryLimit: chatDefaults.recentHistoryLimit,
        entityResolver: _entityResolver,
        loreBudget: chatDefaults.loreBudget,
        experimentalPromptLayout: chatDefaults.experimentalPromptLayout,
      );
      timingsRef.assemblyTotalMs = sw.elapsedMilliseconds;
      // Pull internal sub-timings reported by the assembler itself.
      timingsRef.systemTokenCountMs =
          assemblerResult.timings.systemTokenCountMs;
      timingsRef.retrievalMs = assemblerResult.timings.retrievalMs;
      timingsRef.finalTokenCountMs = assemblerResult.timings.finalTokenCountMs;

      _ref.read(lastRetrievalReportProvider.notifier).state =
          assemblerResult.retrievalReport;

      final memoryTokensTotal = budgetedMemory.fold<int>(
        0,
        (sum, m) => sum + m.tokenCount,
      );
      final previousSnapshot = _ref.read(generationSnapshotProvider(chatId));
      final promptPrefixDiffAudit = await _buildPromptPrefixDiffAudit(
        previousSnapshot: previousSnapshot,
        currentResult: assemblerResult,
        modelRepo: modelRepo,
      );
      final snapshot = GenerationSnapshot.fromAssemblerResult(
        result: assemblerResult,
        modelName: modelRepo.activeModel?.name ?? 'None',
        contextSize: settings.contextSize,
        memoryTokens: memoryTokensTotal,
        promptPrefixDiffAudit: promptPrefixDiffAudit,
      );
      _ref.read(generationSnapshotProvider(chatId).notifier).state = snapshot;

      if (true) {
        // Always log during instrumentation pass
        final report = assemblerResult.retrievalReport;
        final logBuf = StringBuffer();
        logBuf.writeln('\n══════════════════════════════════════════════');
        logBuf.writeln('GENERATION PIPELINE SUMMARY');
        logBuf.writeln('══════════════════════════════════════════════');
        logBuf.writeln('Retrieval');
        logBuf.writeln('  Retrieved entries : ${report.candidates.length}');
        logBuf.writeln('  Injected entries  : ${report.injected.length}');
        logBuf.writeln('  Discarded entries : ${report.discarded.length}');
        logBuf.writeln('');
        logBuf.writeln('Prompt token budget');
        logBuf.writeln(
          '  System & character  : ${report.systemTokens.toString().padLeft(4)} tokens',
        );
        logBuf.writeln(
          '  Conversation history: ${report.historyTokens.toString().padLeft(4)} tokens',
        );
        logBuf.writeln(
          '  Story Knowledge     : ${report.storyKnowledgeTokens.toString().padLeft(4)} tokens',
        );
        logBuf.writeln(
          '  Lorebook            : ${report.lorebookTokens.toString().padLeft(4)} tokens',
        );
        logBuf.writeln(
          '  Remaining budget    : ${report.remainingBudget.toString().padLeft(4)} tokens',
        );
        logBuf.writeln(
          '  Final prompt total  : ${report.finalPromptTokens} / ${report.contextLimit} tokens',
        );
        logBuf.writeln('');
        logBuf.writeln('Retrieval candidates');
        for (final c in report.candidates) {
          final isInjected = report.injected.any(
            (i) =>
                i.candidate.title == c.title && i.candidate.source == c.source,
          );
          final status = isInjected
              ? 'INJECTED'
              : 'DISCARDED (budget exceeded)';
          logBuf.writeln(
            '  • ${c.title.padRight(16)} [${c.source}]  score=${c.score}  kw="${c.matchedKeyword ?? ''}"  ${c.tokenCount} t  → $status',
          );
        }
        logBuf.writeln('');
        logBuf.writeln('Injection position: ${report.injectionPosition}');
        logBuf.writeln('Generation started.');
        logBuf.writeln('══════════════════════════════════════════════');
        developer.log(logBuf.toString(), name: 'PromptEngine');
        await _appLog(logBuf.toString());

        // ── INSTRUMENTATION PASS REPORT ─────────────────────────────────────
        final instBuf = StringBuffer();
        instBuf.writeln('══════════════════════════════════════════════');
        instBuf.writeln('INSTRUMENTATION PASS — INFERENCE DEBUGGING');
        instBuf.writeln('══════════════════════════════════════════════\n');

        // 1. Budget comparison
        instBuf.writeln('[1] BUDGET CALCULATIONS');
        instBuf.writeln(
          '  • Calculated dynamicBudget: ${report.dynamicBudget} tokens',
        );
        instBuf.writeln(
          '  • chatDefaults.loreBudget : ${chatDefaults.loreBudget} tokens\n',
        );

        // 2. Packer decision source
        instBuf.writeln('[2] PACKER BUDGET SOURCE');
        instBuf.writeln(
          '  • Packer Decision Rule: Using min(loreBudget, dynamicBudget) (${report.remainingBudget + report.lorebookTokens + report.storyKnowledgeTokens} tokens).\n',
        );

        // 3. Injected lore entries
        instBuf.writeln(
          '[3] INJECTED LORE ENTRIES (${report.injected.length})',
        );
        if (report.injected.isEmpty) {
          instBuf.writeln('  (No entries injected)');
        } else {
          for (int i = 0; i < report.injected.length; i++) {
            final e = report.injected[i];
            instBuf.writeln(
              '  Entry #${i + 1}: "${e.candidate.title}" [Source: ${e.candidate.source}]',
            );
            instBuf.writeln(
              '    - Estimated Tokens       : ${e.candidate.tokenCount} t',
            );
            instBuf.writeln(
              '    - Cumulative Injected    : ${e.cumulativeTokens} t',
            );
            instBuf.writeln(
              '    - Remaining Budget After : ${e.remainingBudgetAfter} t',
            );
            instBuf.writeln(
              '    - Exact Injection Reason : ${e.injectionReason}',
            );
          }
        }
        instBuf.writeln('');

        // 4. Constant entries
        final constantCandidates = report.candidates
            .where((c) => c.retrievalOrigin == 'constant')
            .toList();
        instBuf.writeln(
          '[4] ENTRIES MARKED isConstant (${constantCandidates.length})',
        );
        if (constantCandidates.isEmpty) {
          instBuf.writeln('  (No constant entries found in active lorebooks)');
        } else {
          for (final c in constantCandidates) {
            final isInjected = report.injected.any(
              (i) =>
                  i.candidate.title == c.title &&
                  i.candidate.source == c.source,
            );
            instBuf.writeln(
              '  • "${c.title}" (${c.tokenCount} t) → ${isInjected ? 'INJECTED (bypassed threshold)' : 'DISCARDED (budget exceeded)'}',
            );
          }
        }
        instBuf.writeln('');

        // 5. Pre-retrieval Entity Resolver Buffer
        instBuf.writeln('[5] PRE-RETRIEVAL ENTITY RESOLVER BUFFER');
        instBuf.writeln(
          '  • recentlyRetrieved buffer (${_entityResolver.state.recentlyRetrieved.length} entries):',
        );
        if (_entityResolver.state.recentlyRetrieved.isEmpty) {
          instBuf.writeln('    (empty)');
        } else {
          for (final name in _entityResolver.state.recentlyRetrieved) {
            instBuf.writeln('    - "$name"');
          }
        }
        instBuf.writeln(
          '  • recentlyMentioned buffer (${_entityResolver.state.recentlyMentioned.length} entries):',
        );
        if (_entityResolver.state.recentlyMentioned.isEmpty) {
          instBuf.writeln('    (empty)');
        } else {
          for (final name in _entityResolver.state.recentlyMentioned) {
            instBuf.writeln('    - "$name"');
          }
        }
        instBuf.writeln(
          '  • primaryEntity: ${_entityResolver.state.primaryEntity ?? 'None'} (turns since mention: ${_entityResolver.state.turnsSincePrimaryMention})\n',
        );

        // 6. Exact scoring path for activated entries
        instBuf.writeln('[6] SCORING PATH FOR ACTIVATED ENTRIES');
        if (report.injected.isEmpty) {
          instBuf.writeln('  (No entries activated)');
        } else {
          for (final e in report.injected) {
            final c = e.candidate;
            instBuf.writeln('  • "${c.title}" [${c.source}]:');
            instBuf.writeln('    - Retrieval Origin: ${c.retrievalOrigin}');
            instBuf.writeln(
              '    - Score           : ${c.score} pts (Base: ${c.baseScore}, Multiplier: ${c.specificityMultiplier}x)',
            );
            instBuf.writeln(
              '    - Matched Keyword : "${c.matchedKeyword ?? 'N/A'}"',
            );
            instBuf.writeln(
              '    - Match Reason    : ${c.matchReason ?? 'N/A'}',
            );
          }
        }
        instBuf.writeln('');

        // 7. Final lorebook token total after packing
        instBuf.writeln('[7] FINAL LOREBOOK TOKEN TOTAL AFTER PACKING');
        instBuf.writeln(
          '  • Lorebook entries total : ${report.lorebookTokens} tokens',
        );
        instBuf.writeln(
          '  • Story Knowledge total  : ${report.storyKnowledgeTokens} tokens',
        );
        instBuf.writeln(
          '  • Combined Injected Total: ${report.lorebookTokens + report.storyKnowledgeTokens} tokens',
        );
        instBuf.writeln('══════════════════════════════════════════════');

        developer.log(instBuf.toString(), name: 'InferenceInstrumentation');
        await _appLog(instBuf.toString());
      }

      // Update Session Statistics
      final totalHistory = state
          .where((m) => m.role != 'system' && !m.isSummary)
          .toList();
      final preGenStats = SessionStatistics(
        modelName: snapshot.modelName,
        quantization: modelRepo.activeModel?.quantization ?? 'N/A',
        contextLimit: snapshot.contextSize,
        promptTokens: snapshot.totalPromptTokens,
        systemTokens: snapshot.systemTokens,
        historyTokens: snapshot.historyTokens,
        knowledgeTokens: snapshot.knowledgeTokens,
        memoryTokens: snapshot.memoryTokens,
        activeLoreEntries: snapshot.injectedKnowledge.length,
        totalMessages: totalHistory.length,
        liveMessages: snapshot.assemblerResult.activeMessages.length,
        truncatedMessages:
            totalHistory.length -
            snapshot.assemblerResult.activeMessages.length,
      );
      _ref
          .read(sessionStatsProvider.notifier)
          .updatePreGenerationStats(preGenStats);

      // 4. Insert temporary assistant message for streaming
      final assistantMsgId = const Uuid().v4();
      final tempAssistantMsg = ChatMessage(
        id: assistantMsgId,
        chatId: chatId,
        role: 'assistant',
        content: '',
        tokenCount: 0,
        createdAt: DateTime.now(),
      );
      state = [...state, tempAssistantMsg];

      // 5. Start streaming generation with typewriter interpolation
      final stopwatch = Stopwatch()..start();
      int tokenCount = 0;
      double tft = 0.0;
      String targetText = '';
      String visibleText = '';

      final Timer
      typewriterTimer = Timer.periodic(const Duration(milliseconds: 15), (
        timer,
      ) {
        if (visibleText.length < targetText.length) {
          // Append 1-2 characters based on lag distance to keep it smooth but catching up
          final int delta = (targetText.length - visibleText.length) > 5
              ? 2
              : 1;
          visibleText += targetText.substring(
            visibleText.length,
            visibleText.length + delta,
          );
          final cleanLiveText = _stripTechnicalSourceMarkers(visibleText);
          state = state.map((m) {
            if (m.id == assistantMsgId) {
              return m.copyWith(content: cleanLiveText);
            }
            return m;
          }).toList();
        }
      });

      final stopSequences = List<String>.from(assemblerResult.stopSequences);
      if (chatSession.userName.isNotEmpty) {
        stopSequences.add('\n${chatSession.userName}:');
        stopSequences.add('${chatSession.userName}:');
      }
      if (profile.displayName.isNotEmpty) {
        stopSequences.add('\n${profile.displayName}:');
      }
      stopSequences.addAll([
        '\nUser:',
        '\nAssistant:',
        '\nSystem:',
        '{{user}}:',
        '</RESPONSE>',
        '</thought>',
        'The user is asking:',
        '\nTicket:',
        '凘',
        '\nassistant\n{{user}}',
        '\n{{user}}',
      ]);
      if (true) {
        await _appLog(
          '══════════════════════════════════════════════\n'
          'PROMPT FORMATTING DEBUG\n'
          '══════════════════════════════════════════════\n'
          'Model Name: ${modelRepo.activeModel?.name}\n'
          'GGUF Filename: ${modelRepo.activeModel?.path}\n'
          'Quantization: ${modelRepo.activeModel?.quantization}\n'
          'Context Size from GGUF: ${modelRepo.activeModel?.contextSize}\n'
          'Allocated Context Size: ${settings.contextSize}\n'
          'Detected Format: ${modelRepo.activeModel?.detectedFormat}\n'
          'User Override: ${modelRepo.activeModel?.promptFormatOverride}\n'
          'Final Resolved Format: $activeFormat\n'
          'Custom Template in use: ${modelRepo.activeModel?.customPromptTemplate != null && modelRepo.activeModel!.customPromptTemplate!.isNotEmpty}\n'
          '══════════════════════════════════════════════',
        );

        await _appLog(
          '══════════════════════════════════════════════\n'
          'PROMPT COMPOSITION SUMMARY\n'
          '══════════════════════════════════════════════\n'
          'Model Name: ${modelRepo.activeModel?.name}\n'
          'GGUF Filename: ${modelRepo.activeModel?.path}\n'
          'Quantization: ${modelRepo.activeModel?.quantization}\n'
          'Context Size from GGUF: ${modelRepo.activeModel?.contextSize}\n'
          'Allocated Context Size: ${settings.contextSize}\n'
          'Total prompt tokens: ${assemblerResult.totalPromptTokens}\n'
          'System tokens: ${assemblerResult.systemTokens}\n'
          'History tokens: ${assemblerResult.historyTokens}\n'
          'Lorebook tokens: ${assemblerResult.retrievalReport.lorebookTokens}\n'
          'Story Knowledge tokens: ${assemblerResult.retrievalReport.storyKnowledgeTokens}\n'
          'Memory tokens: ${budgetedMemory.fold<int>(0, (sum, m) => sum + m.tokenCount)}\n'
          'Remaining context budget: ${assemblerResult.retrievalReport.remainingBudget}\n'
          '══════════════════════════════════════════════',
        );

        developer.log('DEBUG STOP SEQUENCES: $stopSequences');
        developer.log(
          '========= DEBUG FULL PROMPT START (length=${assemblerResult.prompt.length}, messages=${assemblerResult.activeMessages.length}) =========',
        );
        for (var i = 0; i < state.length; i++) {
          developer.log('  MESSAGE $i [${state[i].role}]: ${state[i].content}');
        }
        developer.log(assemblerResult.prompt);
        developer.log('========= DEBUG FULL PROMPT END =========');
      }

      developer.log(
        'Assistant generation started.',
        name: 'StoryKnowledgeTrace',
      );

      // Start model-generation stopwatch (TTFT + duration measured from here).
      _generationSw.reset();
      _generationSw.start();

      bool cancellationRequested = false;
      int postCancelChunkCount = 0;
      int postCancelCharCount = 0;
      int tokensAtCancel = 0;

      int tokensBeforeTts = 0;
      int timeBeforeTtsMs = 0;
      int tokensDuringTts = 0;
      int timeDuringTtsMs = 0;
      int tokensAfterTts = 0;
      int timeAfterTtsMs = 0;
      int lastTokenTime = 0;

      final voiceSettings = profile.voiceSettings;
      final bool autoPlay = voiceSettings?.autoPlay ?? _ref.read(chatDefaultsProvider).autoPlayTts;

      TtsStreamingSession? ttsSession;
      SpeechChunkAccumulator? ttsAccumulator;
      final effectiveVoiceId = (profile.voiceId != null && profile.voiceId!.isNotEmpty)
          ? profile.voiceId!
          : _ref.read(chatDefaultsProvider).selectedVoiceId;

      if (autoPlay && effectiveVoiceId.isNotEmpty) {
        ttsSession = _ref
            .read(chatVoiceServiceProvider)
            .startStreamingSession(voiceId: effectiveVoiceId);
        final bool skipNarrationOverride = voiceSettings?.skipAnnotationText ?? 
            _ref.read(chatDefaultsProvider).skipAnnotationText;

        ttsAccumulator = SpeechChunkAccumulator(
          onChunkEmitted: (chunk) => ttsSession!.addTextChunk(chunk),
          onForceSplitMetrics: () {
            ttsSession!.metrics.forcedMaxLengthSplits++;
          },
          onMergeMetrics: () {
            ttsSession!.metrics.chunkMergeCount++;
          },
          onTimeoutFlushMetrics: () {
            ttsSession!.metrics.forcedTimeoutFlushes++;
          },
          minChunkLength: 30,
          preferredChunkLength: 100,
          maxChunkLength: 220,
          commaSplitThreshold: 100,
          flushTimeout: const Duration(milliseconds: 1500),
          graceWindow: const Duration(milliseconds: 300),
          skipAnnotationText: skipNarrationOverride,
        );
        _activeTtsSession = ttsSession;
        _activeTtsAccumulator = ttsAccumulator;
      }

      _generationSubscription = modelRepo
          .generate(
            assemblerResult.prompt,
            sampling,
            stopSequences: stopSequences,
            owner: GenerationOwner.assistant,
          )
          .listen(
            (chunk) async {
              if (cancellationRequested) {
                postCancelChunkCount++;
                postCancelCharCount += chunk.length;
                _appLog(
                  'Received extra chunk after cancellation. Chunk length: ${chunk.length} chars. Total post-cancel chunks: $postCancelChunkCount, chars: $postCancelCharCount',
                );
              }

              _appLog('Received chunk size: ${chunk.length} chars');

              if (tokenCount == 0) {
                tft = stopwatch.elapsedMilliseconds / 1000.0;
                _currentTimings?.timeToFirstToken = tft;
                if (ttsSession != null &&
                    ttsSession.metrics.llmFirstTokenMs == null) {
                  ttsSession.metrics.llmFirstTokenMs =
                      stopwatch.elapsedMilliseconds;
                }
              }
              tokenCount++;
              targetText += chunk;
              ttsAccumulator?.addText(chunk);

              final int nowTime = stopwatch.elapsedMilliseconds;
              final int elapsed = nowTime - lastTokenTime;
              lastTokenTime = nowTime;

              if (ttsSession != null) {
                if (ttsSession.isSynthesizing) {
                  tokensDuringTts++;
                  timeDuringTtsMs += elapsed;
                } else if (ttsSession.metrics.ttsFirstChunkSubmittedMs ==
                    null) {
                  tokensBeforeTts++;
                  timeBeforeTtsMs += elapsed;
                } else {
                  tokensAfterTts++;
                  timeAfterTtsMs += elapsed;
                }
              }

              // Manual robust stop sequence check to bypass llamadart token truncation bugs
              final lowerText = targetText.toLowerCase();
              final robustStopSequences = <String>[];
              for (final stop in stopSequences) {
                robustStopSequences.add(stop.toLowerCase());
              }
              robustStopSequences.addAll([
                '<|im_start|>',
                '<|im_end|>',
                '<|eot_id|>',
                '<|end_of_text|>',
                'im_start',
                'im_end',
                'eot_id',
                '\nuser',
                '\nassistant',
                '\nsystem',
                'user:',
                'assistant:',
                'system:',
              ]);

              for (final stop in robustStopSequences) {
                if (lowerText.contains(stop)) {
                  final indexOfStop = lowerText.indexOf(stop);

                  if (!cancellationRequested) {
                    cancellationRequested = true;
                    tokensAtCancel = tokenCount;
                    _appLog(
                      '══════════════════════════════════════════════\n'
                      'STOP SEQUENCE TRIGGERED\n'
                      '══════════════════════════════════════════════\n'
                      'Model Name: ${modelRepo.activeModel?.name}\n'
                      'GGUF Filename: ${modelRepo.activeModel?.path}\n'
                      'Quantization: ${modelRepo.activeModel?.quantization}\n'
                      'Matched Stop Sequence: "$stop"\n'
                      'Found at Index: $indexOfStop\n'
                      'Raw Chunk Content: "$chunk"\n'
                      'Generated Tokens Before Cancel: $tokensAtCancel\n'
                      'Cancellation Requested At: ${DateTime.now().toIso8601String()}\n'
                      '══════════════════════════════════════════════',
                    );
                  }

                  targetText = targetText.substring(0, indexOfStop);

                  typewriterTimer.cancel();
                  state = state.map((m) {
                    if (m.id == assistantMsgId) {
                      return m.copyWith(content: targetText);
                    }
                    return m;
                  }).toList();

                  _generationSubscription?.cancel();
                  _ref
                      .read(modelRepositoryProvider)
                      .stopGeneration(owner: GenerationOwner.assistant);
                  ttsAccumulator?.cancel();
                  if (ttsSession != null) {
                    ttsSession.isLlmGenerating = false;

                    final double preTps = timeBeforeTtsMs > 0
                        ? (tokensBeforeTts / (timeBeforeTtsMs / 1000.0))
                        : 0;
                    final double duringTps = timeDuringTtsMs > 0
                        ? (tokensDuringTts / (timeDuringTtsMs / 1000.0))
                        : 0;
                    final double postTps = timeAfterTtsMs > 0
                        ? (tokensAfterTts / (timeAfterTtsMs / 1000.0))
                        : 0;
                    _ref.read(ttsDiagnosticLogsProvider.notifier).state +=
                      '========== LLM THROUGHPUT ==========\n'
                      'Before TTS : ${preTps.toStringAsFixed(2)} tokens/sec\n'
                      'During TTS : ${duringTps.toStringAsFixed(2)} tokens/sec\n'
                      'After TTS  : ${postTps.toStringAsFixed(2)} tokens/sec\n'
                      '====================================\n';

                    ttsSession.cancel();
                  }
                  _activeTtsSession = null;
                  _activeTtsAccumulator = null;

                  // Finish manually since we cancelled the stream
                  await _finishGeneration(
                    chatId,
                    assistantMsgId,
                    assemblerResult,
                    '',
                    tokenCount,
                    chatSession.userName,
                    profile.displayName,
                  );
                  return; // Break out of listen callback
                }
              }

              final now = stopwatch.elapsedMilliseconds;
              final tps = tokenCount / (now / 1000.0);
              _ref.read(inferenceStatsProvider.notifier).state = InferenceStats(
                timeToFirstToken: tft,
                tokensPerSecond: tps,
              );
            },
            onError: (err) {
              typewriterTimer.cancel();
              ttsAccumulator?.cancel();
              ttsSession?.cancel();
              _activeTtsSession = null;
              _activeTtsAccumulator = null;
              _cleanupGeneration();
            },
            onDone: () async {
              _appLog(
                '══════════════════════════════════════════════\n'
                'STREAM TERMINATED\n'
                '══════════════════════════════════════════════\n'
                'Model Name: ${modelRepo.activeModel?.name}\n'
                'GGUF Filename: ${modelRepo.activeModel?.path}\n'
                'Quantization: ${modelRepo.activeModel?.quantization}\n'
                'Cancellation Requested: $cancellationRequested\n'
                'Tokens at Cancel: $tokensAtCancel\n'
                'Final Tokens Generated: $tokenCount\n'
                'Post-Cancel Chunks: $postCancelChunkCount\n'
                'Post-Cancel Chars: $postCancelCharCount\n'
                '══════════════════════════════════════════════',
              );

              typewriterTimer.cancel();
              state = state.map((m) {
                if (m.id == assistantMsgId) {
                  return m.copyWith(content: targetText);
                }
                return m;
              }).toList();

              await _finishGeneration(
                chatId,
                assistantMsgId,
                assemblerResult,
                '',
                tokenCount,
                chatSession.userName,
                profile.displayName,
              );
              ttsAccumulator?.complete();
              if (ttsSession != null) {
                ttsSession.isLlmGenerating = false;

                final double preTps = timeBeforeTtsMs > 0
                    ? (tokensBeforeTts / (timeBeforeTtsMs / 1000.0))
                    : 0;
                final double duringTps = timeDuringTtsMs > 0
                    ? (tokensDuringTts / (timeDuringTtsMs / 1000.0))
                    : 0;
                final double postTps = timeAfterTtsMs > 0
                    ? (tokensAfterTts / (timeAfterTtsMs / 1000.0))
                    : 0;
                _ref.read(ttsDiagnosticLogsProvider.notifier).state +=
                  '========== LLM THROUGHPUT ==========\n'
                  'Before TTS : ${preTps.toStringAsFixed(2)} tokens/sec\n'
                  'During TTS : ${duringTps.toStringAsFixed(2)} tokens/sec\n'
                  'After TTS  : ${postTps.toStringAsFixed(2)} tokens/sec\n'
                  '====================================\n';

                ttsSession.complete();
              }
              _activeTtsSession = null;
              _activeTtsAccumulator = null;
            },
            cancelOnError: true,
          );
    } catch (e) {
      _cleanupGeneration();
      rethrow;
    }
  }

  Future<void> _finishGeneration(
    String chatId,
    String assistantMsgId,
    PromptAssemblerResult assemblerResult,
    String currentChunkContent,
    int tokenCount,
    String userName,
    String characterName,
  ) async {
    // Prevent double execution/crashes on disposed subscriptions
    if (_generationSubscription == null) return;

    // Stop model-generation stopwatch as early as possible.
    _generationSw.stop();
    if (_currentTimings != null) {
      _currentTimings!.generationDurationS =
          _generationSw.elapsed.inMilliseconds / 1000.0;
    }

    // Flush any remaining text
    if (currentChunkContent.isNotEmpty) {
      state = state.map((m) {
        if (m.id == assistantMsgId) {
          return m.copyWith(content: m.content + currentChunkContent);
        }
        return m;
      }).toList();
    }

    final finalMsg = state.firstWhere((m) => m.id == assistantMsgId);
    if (finalMsg.content.isNotEmpty) {
      final cleanContent = _stripThinkingBlocks(
        finalMsg.content,
        userName,
        characterName,
      );

      final modelRepo = _ref.read(modelRepositoryProvider);
      int realTokenCount = 0;
      if (modelRepo.isLoaded) {
        try {
          realTokenCount = await modelRepo.countTokens(cleanContent);
        } catch (_) {
          realTokenCount = cleanContent.length ~/ 4;
        }
      } else {
        realTokenCount = cleanContent.length ~/ 4;
      }

      final finalizedWithTokens = finalMsg.copyWith(
        content: cleanContent,
        tokenCount: realTokenCount,
      );

      // ── Time the save-response DB write ─────────────────────────────────
      final saveSw = Stopwatch()..start();
      // Update state too so UI shows clean content
      state = state
          .map((m) => m.id == assistantMsgId ? finalizedWithTokens : m)
          .toList();
      await _repository.saveMessage(finalizedWithTokens);
      if (_currentTimings != null)
        _currentTimings!.saveResponseMs = saveSw.elapsedMilliseconds;

      developer.log(
        'Assistant message committed.',
        name: 'StoryKnowledgeTrace',
      );

      final eligibleForPromotion = assemblerResult.retrievalReport.injected
          .where((e) {
            final origin = e.candidate.retrievalOrigin;
            return origin != 'broad_keyword' && origin != 'character_identity';
          })
          .map((e) => e.candidate.title)
          .toList();
      _entityResolver.updatePostGeneration(
        finalizedWithTokens.content,
        eligibleForPromotion,
      );

      // Run deterministic citation verification on the unstripped generated response
      final citationResult = CitationVerifier.verify(
        generatedText: finalMsg.content,
        sourceMap: assemblerResult.sourceMap,
        chatId: chatId,
        messageId: assistantMsgId,
      );

      _ref.read(latestCitationVerificationProvider(chatId).notifier).state = citationResult;
      if (citationResult.records.isNotEmpty) {
        final currentCitations = _ref.read(chatCitationsProvider(chatId));
        _ref.read(chatCitationsProvider(chatId).notifier).state = [
          ...currentCitations,
          ...citationResult.records,
        ];
        // Persist verified citations to local SQLite database so they never disappear
        await _repository.saveCitations(citationResult.records);
        developer.log(
          'Citation verification completed & saved to SQLite: ${citationResult.records.length} citations found (${citationResult.verifiedSourceIds.length} verified).',
          name: 'CitationVerification',
        );
      }
    } else {
      // If empty reply, delete placeholder from state
      state = state.where((m) => m.id != assistantMsgId).toList();
    }

    developer.log(
      'Assistant generation finished.',
      name: 'StoryKnowledgeTrace',
    );

    // ── Log unified timing block (Debug Mode only) ────────────────────────
    _totalSw.stop();
    final debugMode = _ref.read(debugModeProvider);
    if (debugMode && _currentTimings != null) {
      final t = _currentTimings!;
      final totalS = _totalSw.elapsed.inMilliseconds / 1000.0;

      String ms(int v) => '$v ms';
      String pad(String label, String value) =>
          '${label.padRight(36, '.')} $value';

      final buf = StringBuffer();
      buf.writeln('\n══════════════════════════════════════════════');
      buf.writeln('GENERATION TIMINGS');
      buf.writeln('══════════════════════════════════════════════');

      if (t.userTokenMs > 0) {
        buf.writeln(pad('User message token count', ms(t.userTokenMs)));
      }
      buf.writeln(pad('Load chat', ms(t.loadChatMs)));
      buf.writeln(pad('Load character', ms(t.loadCharacterMs)));
      buf.writeln(pad('Load memories', ms(t.loadMemoriesMs)));

      if (t.ensureTokensMs > 0) {
        buf.writeln(pad('Ensure message tokens', ms(t.ensureTokensMs)));
        buf.writeln('  msgs processed  : ${t.ensureTokensMsgsProcessed}');
        buf.writeln('  tokenize calls  : ${t.ensureTokensTokenizeCalls}');
        buf.writeln('  db writes       : ${t.ensureTokensDbWrites}');
      }

      buf.writeln(pad('Load lorebooks', ms(t.loadLorebooksMs)));
      if (t.loadLorebooksMs > 0) {
        buf.writeln('  books (enabled) : ${t.lorebookCount}');
        buf.writeln('  total entries   : ${t.loreEntryCount}');
      }

      buf.writeln(pad('Build entity index', ms(t.buildEntityIndexMs)));
      buf.writeln(pad('Entity resolver', ms(t.entityResolverMs)));
      buf.writeln(pad('EOS token lookup', ms(t.eosTokenMs)));
      buf.writeln('');
      buf.writeln(pad('Prompt assembly (total)', ms(t.assemblyTotalMs)));
      buf.writeln(pad('  ↳ System token count', ms(t.systemTokenCountMs)));
      buf.writeln(pad('  ↳ Retrieval', ms(t.retrievalMs)));
      buf.writeln(pad('  ↳ Final prompt token count', ms(t.finalTokenCountMs)));
      buf.writeln(
        pad(
          '  ↳ Other assembly work',
          ms(
            t.assemblyTotalMs -
                t.systemTokenCountMs -
                t.retrievalMs -
                t.finalTokenCountMs,
          ),
        ),
      );
      buf.writeln('');
      buf.writeln('Model generation');
      buf.writeln(
        pad(
          '  Time to first token',
          '${t.timeToFirstToken.toStringAsFixed(2)} s',
        ),
      );
      buf.writeln(
        pad(
          '  Generation duration',
          '${t.generationDurationS.toStringAsFixed(2)} s',
        ),
      );
      buf.writeln('');
      buf.writeln(pad('Save response', ms(t.saveResponseMs)));
      buf.writeln('');
      buf.writeln(pad('TOTAL', '${totalS.toStringAsFixed(2)} s'));
      buf.writeln('══════════════════════════════════════════════');

      developer.log(buf.toString(), name: 'GenerationTimings');
      _ref.read(lastGenerationTimingsProvider.notifier).state = buf
          .toString()
          .trim();
    }
    _currentTimings = null;

    try {
      final modelRepo = _ref.read(modelRepositoryProvider);
      final rawPerf = await modelRepo.getPerformanceContext();
      final perf = rawPerf != null
          ? InferenceAuditData.fromBackendPerf(rawPerf)
          : null;
      if (perf != null) {
        final promptEvalSpeed = perf.promptEvalMs > 0
            ? (perf.promptEvalTokens / (perf.promptEvalMs / 1000.0))
                  .toStringAsFixed(2)
            : '0.00';
        final genSpeed = perf.evalMs > 0
            ? (perf.evalTokens / (perf.evalMs / 1000.0)).toStringAsFixed(2)
            : '0.00';
        await _appLog(
          '══════════════════════════════════════════════\n'
          'KV CACHE & INFERENCE PIPELINE AUDIT (TURN ${perf.turnNumber})\n'
          '══════════════════════════════════════════════\n'
          'Turn number: ${perf.turnNumber}\n'
          'Incoming prompt token count: ${perf.incomingPromptTokens}\n'
          'ctx.cachedPromptTokens.length before prompt ingestion: ${perf.cachedPromptTokensBefore}\n'
          'sharedPrefixLength returned by _sharedPrefixLength(): ${perf.sharedPrefixLength}\n'
          'Number of prompt tokens reused: ${perf.promptTokensReused}\n'
          'Number of prompt tokens re-evaluated: ${perf.promptTokensReevaluated}\n'
          'Arguments passed to llama_memory_seq_rm: ${perf.memorySeqRmArgs}\n'
          'Whether ctx.cachedPromptTokens is updated after generation finishes: ${perf.cachedPromptTokensUpdatedAfterGen}\n'
          'Length of ctx.cachedPromptTokens immediately after generation completes: ${perf.cachedPromptTokensAfter}\n'
          'Length of the generated assistant response in tokens: ${perf.assistantResponseLength}\n'
          '──────────────────────────────────────────────\n'
          'LLAMA.CPP NATIVE PERFORMANCE METRICS\n'
          '──────────────────────────────────────────────\n'
          'Prompt evaluation time (ms): ${perf.promptEvalMs.toStringAsFixed(2)} ms\n'
          'Prompt evaluation tokens: ${perf.promptEvalTokens}\n'
          'Prompt evaluation tok/s: $promptEvalSpeed tok/s\n'
          'Generation time (ms): ${perf.evalMs.toStringAsFixed(2)} ms\n'
          'Generation tokens: ${perf.evalTokens}\n'
          'Generation tok/s: $genSpeed tok/s\n'
          'Sampling time (ms): ${perf.sampleMs.toStringAsFixed(2)} ms\n'
          'Decode time (ms): ${(perf.decodeMs ?? 0.0).toStringAsFixed(2)} ms\n'
          '══════════════════════════════════════════════',
        );
      }
    } catch (e) {
      developer.log('Failed to fetch performance context: $e');
    }

    _cleanupGeneration();

    // TRIGGER STORY KNOWLEDGE EXTRACTION HERE
    final chatDefaults = _ref.read(chatDefaultsProvider);
    _processNewlyRemovedMessages(
      assemblerResult.removedMessages,
      chatDefaults,
    ).catchError((e) {
      developer.log(
        'Background StoryKnowledge newly removed processing failed: $e',
      );
    });

    _ref.invalidate(chatListProvider);
  }

  Future<void> stop() async {
    final modelRepo = _ref.read(modelRepositoryProvider);
    await modelRepo.stopGeneration(owner: GenerationOwner.assistant);
    _activeTtsAccumulator?.cancel();
    _activeTtsAccumulator = null;
    _activeTtsSession?.cancel();
    _activeTtsSession = null;
    _ref.read(chatVoiceServiceProvider).cancelSynthesis();
    _cleanupGeneration();
  }

  void _cleanupGeneration() {
    _generationSubscription?.cancel();
    _generationSubscription = null;
    _ref
        .read(modelRepositoryProvider)
        .stopGeneration(owner: GenerationOwner.assistant);
    _ref.read(isGeneratingProvider.notifier).state = false;
  }

  /// Returns per-call metrics so the caller can include them in the timing log.
  Future<({int processed, int tokenizeCalls, int dbWrites})>
  _ensureMessageTokensCalculated() async {
    final modelRepo = _ref.read(modelRepositoryProvider);
    if (!modelRepo.isLoaded)
      return (processed: 0, tokenizeCalls: 0, dbWrites: 0);

    int processed = 0;
    int tokenizeCalls = 0;
    int dbWrites = 0;

    List<ChatMessage> currentList = List.from(state);
    bool stateChanged = false;

    for (int i = 0; i < currentList.length; i++) {
      final msg = currentList[i];
      if (msg.tokenCount <= 0 && msg.content.isNotEmpty) {
        processed++;
        try {
          tokenizeCalls++;
          final count = await modelRepo.countTokens(msg.content);
          final updated = msg.copyWith(tokenCount: count);
          currentList[i] = updated;
          dbWrites++;
          await _repository.saveMessage(updated);
          stateChanged = true;
        } catch (e, stack) {
          developer.log(
            'Error calculating tokens in _ensureMessageTokensCalculated: $e\n$stack',
          );
        }
      }
    }

    if (stateChanged) {
      state = currentList;
    }

    return (
      processed: processed,
      tokenizeCalls: tokenizeCalls,
      dbWrites: dbWrites,
    );
  }

  Future<void> _calculateMessageTokens(ChatMessage message) async {
    try {
      final modelRepo = _ref.read(modelRepositoryProvider);
      int count = 0;
      if (modelRepo.isLoaded) {
        count = await modelRepo.countTokens(message.content);
      } else {
        count = message.content.length ~/ 4;
      }

      if (count > 0 || message.content.isEmpty) {
        await _repository.saveMessage(message.copyWith(tokenCount: count));
        // Update local state list to show correct tokens count in inspectors
        state = state
            .map((m) => m.id == message.id ? m.copyWith(tokenCount: count) : m)
            .toList();
      }
    } catch (e, stack) {
      developer.log('Error in _calculateMessageTokens: $e\n$stack');
      // Fallback if model fails
      final count = message.content.length ~/ 4;
      await _repository.saveMessage(message.copyWith(tokenCount: count));
      state = state
          .map((m) => m.id == message.id ? m.copyWith(tokenCount: count) : m)
          .toList();
    }
  }

  Future<String> _buildPromptPrefixDiffAudit({
    required GenerationSnapshot? previousSnapshot,
    required PromptAssemblerResult currentResult,
    required ModelRepository modelRepo,
  }) async {
    if (previousSnapshot == null) {
      return 'PROMPT PREFIX DIFF\n'
          'No previous assembled prompt is available for this chat yet. '
          'The next generation will compare Turn N with Turn N+1 before generation.';
    }

    try {
      final previousResult = previousSnapshot.assemblerResult;
      final previousTokens = await modelRepo.tokenize(previousResult.prompt);
      final currentTokens = await modelRepo.tokenize(currentResult.prompt);
      final firstDifferentToken = _firstDifferentTokenIndex(
        previousTokens,
        currentTokens,
      );
      final previousSection = await _sectionForTokenIndex(
        previousResult,
        firstDifferentToken,
        modelRepo,
      );
      final currentSection = await _sectionForTokenIndex(
        currentResult,
        firstDifferentToken,
        modelRepo,
      );
      final historyDifference = _firstDifferingHistoryMessage(
        previousResult.activeMessages,
        currentResult.activeMessages,
      );
      final storyDiff = _compareStoryKnowledge(previousResult, currentResult);
      final historyDiff = _compareHistoryWindows(previousResult, currentResult);
      final sectionDiff = _buildSectionDiff(
        previousResult,
        currentResult,
        previousSection,
        currentSection,
      );

      final buffer = StringBuffer();
      buffer.writeln('PROMPT PREFIX DIFF');
      buffer.writeln('Previous prompt tokens: ${previousTokens.length}');
      buffer.writeln('Current prompt tokens : ${currentTokens.length}');
      buffer.writeln('First differing token : $firstDifferentToken');
      buffer.writeln('Previous section      : $previousSection');
      buffer.writeln('Current section       : $currentSection');
      buffer.writeln('');
      buffer.writeln('Story Knowledge');
      buffer.writeln(
        '  section identical : ${previousResult.storyKnowledgeSection == currentResult.storyKnowledgeSection}',
      );
      buffer.writeln('  order changed     : ${storyDiff.orderChanged}');
      buffer.writeln(
        '  rewritten entries : ${storyDiff.rewritten.isEmpty ? 'none' : storyDiff.rewritten.join(', ')}',
      );
      buffer.writeln(
        '  inserted entries  : ${storyDiff.inserted.isEmpty ? 'none' : storyDiff.inserted.join(', ')}',
      );
      buffer.writeln(
        '  deleted entries   : ${storyDiff.deleted.isEmpty ? 'none' : storyDiff.deleted.join(', ')}',
      );
      if (storyDiff.previousOrder.isNotEmpty ||
          storyDiff.currentOrder.isNotEmpty) {
        buffer.writeln(
          '  previous order    : ${storyDiff.previousOrder.isEmpty ? 'none' : storyDiff.previousOrder.join(' | ')}',
        );
        buffer.writeln(
          '  current order     : ${storyDiff.currentOrder.isEmpty ? 'none' : storyDiff.currentOrder.join(' | ')}',
        );
      }
      buffer.writeln('');
      buffer.writeln('History');
      buffer.writeln('  window moved      : ${historyDiff.moved.isNotEmpty}');
      buffer.writeln(
        '  moved messages    : ${historyDiff.moved.isEmpty ? 'none' : historyDiff.moved.join(', ')}',
      );
      buffer.writeln(
        '  newly pruned      : ${historyDiff.pruned.isEmpty ? 'none' : historyDiff.pruned.join(', ')}',
      );
      buffer.writeln(
        '  current removed   : ${currentResult.removedMessages.isEmpty ? 'none' : currentResult.removedMessages.map(_messageLabel).join(', ')}',
      );
      if ((previousSection == 'History' || currentSection == 'History') &&
          historyDifference != null) {
        buffer.writeln(
          '  first differing serialized message: $historyDifference',
        );
      }
      buffer.writeln('');
      buffer.writeln(sectionDiff);

      return buffer.toString().trim();
    } catch (e, stack) {
      developer.log('Prompt prefix diff instrumentation failed: $e\n$stack');
      return 'PROMPT PREFIX DIFF failed: $e';
    }
  }

  int _firstDifferentTokenIndex(
    List<int> previousTokens,
    List<int> currentTokens,
  ) {
    final maxShared = previousTokens.length < currentTokens.length
        ? previousTokens.length
        : currentTokens.length;
    var index = 0;
    while (index < maxShared && previousTokens[index] == currentTokens[index]) {
      index++;
    }
    return index;
  }

  Future<String> _sectionForTokenIndex(
    PromptAssemblerResult result,
    int tokenIndex,
    ModelRepository modelRepo,
  ) async {
    final ranges = <_PromptSectionRange>[];
    await _addSectionRange(
      ranges,
      result.prompt,
      'Memory',
      result.memorySection,
      modelRepo,
    );
    await _addSectionRange(
      ranges,
      result.prompt,
      'Story Knowledge',
      result.storyKnowledgeSection,
      modelRepo,
    );
    await _addSectionRange(
      ranges,
      result.prompt,
      'Lorebook',
      result.lorebookSection,
      modelRepo,
    );

    for (final message in result.activeMessages) {
      final content = message.content;
      if (content.trim().isEmpty) continue;
      await _addSectionRange(
        ranges,
        result.prompt,
        'History',
        content,
        modelRepo,
      );
    }

    ranges.sort((a, b) => a.startToken.compareTo(b.startToken));
    for (final range in ranges) {
      if (tokenIndex >= range.startToken && tokenIndex < range.endToken) {
        return range.name;
      }
    }

    final storyStart = await _sectionStartToken(
      result.prompt,
      result.storyKnowledgeSection,
      modelRepo,
    );
    if (storyStart != null && tokenIndex >= storyStart)
      return 'Story Knowledge';
    final loreStart = await _sectionStartToken(
      result.prompt,
      result.lorebookSection,
      modelRepo,
    );
    if (loreStart != null && tokenIndex >= loreStart) return 'Lorebook';
    final historyStart = result.activeMessages.isEmpty
        ? null
        : await _sectionStartToken(
            result.prompt,
            result.activeMessages.first.content,
            modelRepo,
          );
    if (historyStart != null && tokenIndex >= historyStart) return 'History';
    return 'System/Character';
  }

  Future<void> _addSectionRange(
    List<_PromptSectionRange> ranges,
    String prompt,
    String name,
    String sectionText,
    ModelRepository modelRepo,
  ) async {
    if (sectionText.trim().isEmpty) return;
    final start = prompt.indexOf(sectionText.trim());
    if (start < 0) return;
    final startToken = start == 0
        ? 0
        : (await modelRepo.tokenize(prompt.substring(0, start))).length;
    final endToken = (await modelRepo.tokenize(
      prompt.substring(0, start + sectionText.trim().length),
    )).length;
    ranges.add(_PromptSectionRange(name, startToken, endToken));
  }

  Future<int?> _sectionStartToken(
    String prompt,
    String sectionText,
    ModelRepository modelRepo,
  ) async {
    if (sectionText.trim().isEmpty) return null;
    final start = prompt.indexOf(sectionText.trim());
    if (start < 0) return null;
    if (start == 0) return 0;
    return (await modelRepo.tokenize(prompt.substring(0, start))).length;
  }

  _StoryKnowledgeDiff _compareStoryKnowledge(
    PromptAssemblerResult previous,
    PromptAssemblerResult current,
  ) {
    final previousEntries = _storyKnowledgeEntries(previous);
    final currentEntries = _storyKnowledgeEntries(current);
    final previousKeys = previousEntries.map((e) => e.key).toList();
    final currentKeys = currentEntries.map((e) => e.key).toList();
    final previousSet = previousKeys.toSet();
    final currentSet = currentKeys.toSet();
    final inserted = currentKeys
        .where((k) => !previousSet.contains(k))
        .toList();
    final deleted = previousKeys.where((k) => !currentSet.contains(k)).toList();
    final rewritten = <String>[];

    for (final previousEntry in previousEntries) {
      final currentEntry = _findStoryEntry(currentEntries, previousEntry.key);
      if (currentEntry != null &&
          (currentEntry.content != previousEntry.content ||
              currentEntry.fragment != previousEntry.fragment)) {
        rewritten.add(previousEntry.key);
      }
    }

    final commonPrevious = previousKeys.where(currentSet.contains).toList();
    final commonCurrent = currentKeys.where(previousSet.contains).toList();

    return _StoryKnowledgeDiff(
      previousOrder: previousKeys,
      currentOrder: currentKeys,
      orderChanged: !_sameStringList(commonPrevious, commonCurrent),
      inserted: inserted,
      deleted: deleted,
      rewritten: rewritten,
    );
  }

  List<_StoryKnowledgeEntry> _storyKnowledgeEntries(
    PromptAssemblerResult result,
  ) {
    return result.retrievalReport.injected
        .where((entry) => entry.candidate.source == 'story_knowledge')
        .map(
          (entry) => _StoryKnowledgeEntry(
            '${entry.candidate.category}:${entry.candidate.title}',
            entry.originalContent,
            entry.injectedPromptFragment,
          ),
        )
        .toList();
  }

  _StoryKnowledgeEntry? _findStoryEntry(
    List<_StoryKnowledgeEntry> entries,
    String key,
  ) {
    for (final entry in entries) {
      if (entry.key == key) return entry;
    }
    return null;
  }

  _HistoryWindowDiff _compareHistoryWindows(
    PromptAssemblerResult previous,
    PromptAssemblerResult current,
  ) {
    final previousIndex = <String, int>{};
    final currentIndex = <String, int>{};
    for (var i = 0; i < previous.activeMessages.length; i++) {
      previousIndex[previous.activeMessages[i].id] = i;
    }
    for (var i = 0; i < current.activeMessages.length; i++) {
      currentIndex[current.activeMessages[i].id] = i;
    }

    final moved = <String>[];
    final pruned = <String>[];
    for (final message in previous.activeMessages) {
      final newIndex = currentIndex[message.id];
      if (newIndex == null) {
        pruned.add(_messageLabel(message));
      } else if (newIndex != previousIndex[message.id]) {
        moved.add(
          '${_messageLabel(message)} ${previousIndex[message.id]}->$newIndex',
        );
      }
    }

    return _HistoryWindowDiff(moved: moved, pruned: pruned);
  }

  String? _firstDifferingHistoryMessage(
    List<ChatMessage> previous,
    List<ChatMessage> current,
  ) {
    final maxLen = previous.length < current.length
        ? previous.length
        : current.length;
    for (var i = 0; i < maxLen; i++) {
      final a = previous[i];
      final b = current[i];
      if (a.id != b.id || a.role != b.role || a.content != b.content) {
        return 'index $i: previous=${_messageLabel(a)} current=${_messageLabel(b)}';
      }
    }
    if (previous.length != current.length) {
      return 'history length differs: previous=${previous.length} current=${current.length}';
    }
    return null;
  }

  String _buildSectionDiff(
    PromptAssemblerResult previous,
    PromptAssemblerResult current,
    String previousSection,
    String currentSection,
  ) {
    final previousText = _sectionText(previous, previousSection);
    final currentText = _sectionText(current, currentSection);
    final normalizedPrevious = previousSection == 'System/Character'
        ? 'System_Character'
        : previousSection.replaceAll(' ', '_');
    final normalizedCurrent = currentSection == 'System/Character'
        ? 'System_Character'
        : currentSection.replaceAll(' ', '_');
    return _unifiedDiff(
      previousText,
      currentText,
      previousLabel: 'previous/$normalizedPrevious',
      currentLabel: 'current/$normalizedCurrent',
    );
  }

  String _sectionText(PromptAssemblerResult result, String section) {
    switch (section) {
      case 'Memory':
        return result.memorySection;
      case 'Story Knowledge':
        return result.storyKnowledgeSection;
      case 'Lorebook':
        return result.lorebookSection;
      case 'History':
        return result.historySection;
      default:
        return result.systemSection;
    }
  }

  String _unifiedDiff(
    String previous,
    String current, {
    required String previousLabel,
    required String currentLabel,
  }) {
    final previousLines = previous.split('\n');
    final currentLines = current.split('\n');
    var first = 0;
    final max = previousLines.length < currentLines.length
        ? previousLines.length
        : currentLines.length;
    while (first < max && previousLines[first] == currentLines[first]) {
      first++;
    }

    if (first == previousLines.length && first == currentLines.length) {
      return 'Unified diff\n--- $previousLabel\n+++ $currentLabel\n(no differences in selected section)';
    }

    final start = first > 3 ? first - 3 : 0;
    final previousEnd = _minInt(previousLines.length, first + 18);
    final currentEnd = _minInt(currentLines.length, first + 18);
    final buffer = StringBuffer();
    buffer.writeln('Unified diff');
    buffer.writeln('--- $previousLabel');
    buffer.writeln('+++ $currentLabel');
    buffer.writeln(
      '@@ -${start + 1},${previousEnd - start} +${start + 1},${currentEnd - start} @@',
    );

    for (var i = start; i < first; i++) {
      buffer.writeln(' ${previousLines[i]}');
    }
    for (var i = first; i < previousEnd; i++) {
      buffer.writeln('-${previousLines[i]}');
    }
    for (var i = first; i < currentEnd; i++) {
      buffer.writeln('+${currentLines[i]}');
    }
    return buffer.toString().trimRight();
  }

  bool _sameStringList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  int _minInt(int a, int b) => a < b ? a : b;

  String _messageLabel(ChatMessage message) {
    final compact = message.content.replaceAll('\n', ' ').trim();
    final preview = compact.length > 48
        ? '${compact.substring(0, 48)}...'
        : compact;
    return '${message.role}:${message.id} "$preview"';
  }

  /// Strips `<thinking>...</thinking>` blocks from content.
  /// Handles two cases:
  ///   1. Full block: model output contains both `<thinking>` and `</thinking>`
  ///   2. Dangling close: the opening `<thinking>` was injected as the generation
  ///      prompt prefix, so model output only contains the closing `</thinking>`
  String _stripThinkingBlocks(
    String content,
    String userName,
    String characterName,
  ) {
    // Case 1: strip complete <thinking>...</thinking> blocks (any variant)
    String result = content
        .replaceAll(RegExp(r'<thinking>.*?</thinking>', dotAll: true), '')
        .replaceAll(RegExp(r'<think>.*?</think>', dotAll: true), '')
        .replaceAll(RegExp(r'<RESPONSE>\s*', dotAll: true), '')
        .replaceAll(RegExp(r'\s*</RESPONSE>', dotAll: true), '');

    final thoughtEnd = result.lastIndexOf('</thought>');
    if (thoughtEnd != -1) {
      result = result.substring(thoughtEnd + '</thought>'.length);
    }

    // Clean up any leaked stop sequences that might have been yielded before the engine stopped
    final leakPatterns = [
      'The user is asking:',
      '{{user}}:',
      'User:',
      'Assistant:',
      'System:',
    ];
    if (userName.isNotEmpty) {
      leakPatterns.add('$userName:');
      leakPatterns.add('\n$userName:');
    }

    for (final leak in leakPatterns) {
      if (result.endsWith(leak)) {
        result = result.substring(0, result.length - leak.length);
      }
    }

    // Case 2: if a dangling </thinking> or </think> remains (opening was in the prompt),
    // we want to strip the thoughts before them.
    // However, if the model wrote the entire response inside the thinking block,
    // stripping everything before the tag will make the response empty. In that case,
    // we fallback to keeping the text and just removing the tags.
    if (result.contains('</thinking>')) {
      final stripped = result
          .replaceAll(RegExp(r'^.*?</thinking>', dotAll: true), '')
          .trim();
      if (stripped.isNotEmpty) {
        result = stripped;
      } else {
        result = result.replaceAll('</thinking>', '').trim();
      }
    }
    if (result.contains('</think>')) {
      final stripped = result
          .replaceAll(RegExp(r'^.*?</think>', dotAll: true), '')
          .trim();
      if (stripped.isNotEmpty) {
        result = stripped;
      } else {
        result = result.replaceAll('</think>', '').trim();
      }
    }

    result = result.trim();

    // Clean up any leaked prefixes from the BEGINNING of the finalized text
    final prefixPatterns = [
      '$characterName:',
      '$userName:',
      'User:',
      'Assistant:',
      'System:',
      'Ticket:',
      '凘',
    ];
    for (final prefix in prefixPatterns) {
      if (result.startsWith(prefix)) {
        result = result.substring(prefix.length).trim();
      } else if (result.startsWith('*$prefix*')) {
        result = result.substring(prefix.length + 2).trim();
      }
    }

    if (result.endsWith('凘')) {
      result = result.substring(0, result.length - 1).trim();
    }

    result = _stripTechnicalSourceMarkers(result).trim();
    return result;
  }

  static String _stripTechnicalSourceMarkers(String text) {
    if (text.isEmpty) return text;
    var result = text;
    // 1. Strip raw delimiter headers: --- SOURCE_ID=... --- or --- Reference Source ... ---
    result = result.replaceAll(RegExp(r'---\s*(?:\[?\s*SOURCE(?:_ID)?\s*[:=].*?\]?|Reference Source.*?)\s*---', caseSensitive: false), '');
    // 2. Strip bracketed / parenthesized SOURCE_ID tags: [SOURCE_ID=...], (SOURCE_ID=...)
    result = result.replaceAll(RegExp(r'[\[\(]\s*SOURCE(?:_ID)?\s*[:=][^\]\)]+[\]\)]', caseSensitive: false), '');
    // 3. Strip standalone SOURCE_ID=...
    result = result.replaceAll(RegExp(r'\bSOURCE(?:_ID)?=[a-zA-Z0-9_\-]+\b', caseSensitive: false), '');
    // 4. Strip bracketed / parenthesized web IDs: [web_...], (web_...), [source_1], (source_1)
    result = result.replaceAll(RegExp(r'[\[\(]\s*(?:web|source)_[a-zA-Z0-9_\-]+\s*[\]\)]', caseSensitive: false), '');
    // 5. Strip bracketed web domain markers: [Web: seekersguidance.org], [Web: ...], [Source: ...]
    result = result.replaceAll(RegExp(r'[\[\(]\s*(?:Web|Source)\s*:\s*[^\]\)]+[\]\)]', caseSensitive: false), '');
    // 6. Strip standalone web slugs e.g. web_seekersguidance_1 or web_0
    result = result.replaceAll(RegExp(r'\bweb_[a-zA-Z0-9_\-]+\b', caseSensitive: false), '');
    // 7. Strip evidence boundaries
    result = result.replaceAll(RegExp(r'\[\/?(?:END )?ISLAMIC EVIDENCE.*?\]', caseSensitive: false), '');
    // 8. Clean leftover empty brackets and parenthetical remnants like [Quran 2:255] ():
    result = result.replaceAllMapped(RegExp(r'(\[[^\]]+\])\s*\(\s*\)'), (m) => m.group(1)!);
    result = result.replaceAll(RegExp(r'\s*\(\s*\)'), '');
    result = result.replaceAll(RegExp(r'\s*\[\s*\]'), '');
    result = result.replaceAllMapped(RegExp(r'[ \t]+([:;,.])'), (m) => m.group(1)!);
    result = result.replaceAll(RegExp(r'[ \t]{2,}'), ' ');
    return result;
  }

  Future<void> _processNewlyRemovedMessages(
    List<ChatMessage> removedMessages,
    ChatDefaultsState chatDefaults, {
    bool forceFlush = false,
  }) async {
    final newlyRemoved = removedMessages
        .where((m) => !m.storyKnowledgeProcessed)
        .toList();

    final statusNotifier = _ref.read(
      storyKnowledgeStatusProvider(chatId).notifier,
    );

    if (newlyRemoved.isEmpty) {
      if (mounted) statusNotifier.state = 'Idle';
      return;
    }

    final batchSize = chatDefaults.skBatchSize;

    if (newlyRemoved.length < batchSize && !forceFlush) {
      if (mounted)
        statusNotifier.state =
            'Story Memory queued (${newlyRemoved.length}/$batchSize)';
      return;
    }

    if (mounted) {
      _ref.read(storyKnowledgeErrorProvider(chatId).notifier).state = null;
    }

    final generator = _ref.read(storyKnowledgeGeneratorProvider);

    // Process up to `batchSize` messages (always respect batch size to prevent context limit crashes)
    final end = (newlyRemoved.length > batchSize)
        ? batchSize
        : newlyRemoved.length;
    final batch = newlyRemoved.sublist(0, end);

    developer.log(
      'Story Knowledge queue started.',
      name: 'StoryKnowledgeTrace',
    );
    if (mounted) statusNotifier.state = 'Updating Story Memory...';

    String? activeCharName;
    try {
      final chatSession = await _repository.getChatById(chatId);
      if (chatSession != null) {
        final profileRepo = _ref.read(assistantProfileRepositoryProvider);
        final profileData = await profileRepo.getProfile();
        activeCharName = profileData.displayName;
      }
    } catch (_) {}

    try {
      final outcome = await generator.extractAndApply(
        chatId: chatId,
        removedChunk: batch,
        chatDefaults: chatDefaults,
        entityResolver: _entityResolver,
        activeCharacterName: activeCharName,
      );

      final result = outcome.result;
      final classification = outcome.classification;
      final writtenTitles = outcome.writtenTitles;

      if (result == StoryKnowledgeResult.preempted || classification == StoryKnowledgeClassification.generationCancelled) {
        if (mounted) {
          statusNotifier.state =
              'Story Memory update paused (Assistant active).';
        }
        return;
      }

      final updatedList = <ChatMessage>[];
      for (final msg in batch) {
        final updated = msg.copyWith(storyKnowledgeProcessed: true);
        await _repository.saveMessage(updated);
        updatedList.add(updated);
      }

      if (writtenTitles.isNotEmpty) {
        final compactor = _ref.read(storyKnowledgeCompactorProvider);
        compactor
            .compactIfNeeded(
              chatId: chatId,
              onlyTitles: writtenTitles,
              thresholdTokens: chatDefaults.skCompactionThreshold,
              targetMaxTokens: chatDefaults.skCompactionTarget,
              chatDefaults: chatDefaults,
            )
            .catchError((e) {
              developer.log(
                'Background compaction failed: $e',
                name: 'SKCompactor',
              );
            });
      }

      if (mounted) {
        state = state.map((m) {
          final match = updatedList.firstWhere(
            (u) => u.id == m.id,
            orElse: () => m,
          );
          return match;
        }).toList();

        if (classification == StoryKnowledgeClassification.validationRejectedAll) {
          statusNotifier.state =
              'Generation completed.\nAccepted: ${outcome.acceptedCount}\nRejected: ${outcome.rejectedCount}';
        } else if (classification == StoryKnowledgeClassification.success) {
          statusNotifier.state = 'Story Memory updated ✓';
        } else {
          statusNotifier.state = 'No new Story Memory found.';
        }

        _appLog('Story Knowledge Extraction Complete (${classification.label})\n\nDiagnostics:\n${outcome.rejectionReasons.join('\n')}\n\n--- RAW PROMPT ---\n${outcome.rawPrompt}\n\n--- RAW MODEL RESPONSE ---\n${outcome.rawResponse}');

        // Auto-hide after 4 seconds
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted &&
              (statusNotifier.state == 'Story Memory updated ✓' ||
                  statusNotifier.state == 'No new Story Memory found.' ||
                  statusNotifier.state.startsWith('Generation completed.'))) {
            statusNotifier.state = 'Idle';
          }
        });
      }
      developer.log(
        'Story Knowledge batch processed with classification: ${classification.label}',
        name: 'StoryKnowledgeTrace',
      );
      developer.log(
        'Pending counter decremented for batch.',
        name: 'GeneratorQueueManager',
      );
    } catch (e, stack) {
      String classificationReason = 'Unknown Error ($e)';
      if (e is StoryKnowledgeDiagnosticException) {
        classificationReason = '${e.classification.label}: ${e.message}';
        if (e.rawPrompt.isNotEmpty || e.rawResponse.isNotEmpty) {
          _appLog('Story Knowledge Generation Failed (${e.classification.label}).\n\nError Details:\n${e.message}\n\n--- RAW PROMPT ---\n${e.rawPrompt}\n\n--- RAW MODEL RESPONSE ---\n${e.rawResponse}');
        }
      } else {
        final eStr = e.toString().toLowerCase();
        if (eStr.contains('timeout')) {
          classificationReason = 'Generation Timeout ($e)';
        } else if (eStr.contains('cancel') || eStr.contains('preempt') || eStr.contains('abort')) {
          classificationReason = 'Generation Cancelled ($e)';
        } else if (eStr.contains('parse') || eStr.contains('format')) {
          classificationReason = 'Parser Error ($e)';
        } else if (eStr.contains('database') || eStr.contains('drift') || eStr.contains('sqlite')) {
          classificationReason = 'Database Write Failed ($e)';
        } else {
          classificationReason = 'Backend Error ($e)';
        }
      }

      developer.log(
        'Background StoryKnowledge batch processing failed: $classificationReason',
        error: e,
        stackTrace: stack,
        name: 'GeneratorQueueManager',
      );
      if (mounted) {
        statusNotifier.state =
            'Story Memory failed (${classificationReason.split(':').first}). Will retry automatically.';
        _ref.read(storyKnowledgeErrorProvider(chatId).notifier).state = classificationReason;
      }
      rethrow;
    }
  }

  Future<void> forceExtractStoryKnowledge() async {
    final chatSession = await _repository.getChatById(chatId);
    if (chatSession == null) return;

    bool hasMore = true;
    while (hasMore) {
      final chatDefaults = _ref.read(chatDefaultsProvider);
      final stats = _ref.read(sessionStatsProvider);

      // Re-evaluate pending messages on each iteration using live state
      final totalHistory = state
          .where((m) => m.role != 'system' && !m.isSummary)
          .toList();
      final liveStartIdx = totalHistory.length - stats.liveMessages;
      final liveIds = totalHistory
          .skip(liveStartIdx < 0 ? 0 : liveStartIdx)
          .map((m) => m.id)
          .toSet();

      final truncatedMessages = totalHistory
          .where((m) => !liveIds.contains(m.id))
          .toList();
      final pendingCount = truncatedMessages
          .where((m) => !m.storyKnowledgeProcessed)
          .length;

      if (pendingCount == 0) {
        hasMore = false;
        break;
      }

      try {
        await _processNewlyRemovedMessages(
          truncatedMessages,
          chatDefaults,
          forceFlush: true,
        );

        final status = _ref.read(storyKnowledgeStatusProvider(chatId));
        if (status.contains('failed') || status.contains('paused')) {
          break; // Stop iterating if there is an error or it gets preempted by the Assistant
        }
      } catch (e) {
        developer.log('Force extraction failed: $e');
        break;
      }
    }
  }

  @override
  void dispose() {
    _activeTtsAccumulator?.cancel();
    _activeTtsAccumulator = null;
    _activeTtsSession?.cancel();
    _activeTtsSession = null;
    _ref.read(chatVoiceServiceProvider).cancelSynthesis();
    _cleanupGeneration();

    // Force flush any pending truncated messages on exit
    final totalHistory = state
        .where((m) => m.role != 'system' && !m.isSummary)
        .toList();
    final stats = _ref.read(sessionStatsProvider);
    final liveStartIdx = totalHistory.length - stats.liveMessages;
    final liveIds = totalHistory
        .skip(liveStartIdx < 0 ? 0 : liveStartIdx)
        .map((m) => m.id)
        .toSet();
    final truncatedMessages = totalHistory
        .where((m) => !liveIds.contains(m.id))
        .toList();
    final chatDefaults = _ref.read(chatDefaultsProvider);

    _processNewlyRemovedMessages(
      truncatedMessages,
      chatDefaults,
      forceFlush: true,
    ).catchError((_) {});

    super.dispose();
  }
}

class _PromptSectionRange {
  final String name;
  final int startToken;
  final int endToken;

  const _PromptSectionRange(this.name, this.startToken, this.endToken);
}

class _StoryKnowledgeEntry {
  final String key;
  final String content;
  final String fragment;

  const _StoryKnowledgeEntry(this.key, this.content, this.fragment);
}

class _StoryKnowledgeDiff {
  final List<String> previousOrder;
  final List<String> currentOrder;
  final bool orderChanged;
  final List<String> inserted;
  final List<String> deleted;
  final List<String> rewritten;

  const _StoryKnowledgeDiff({
    required this.previousOrder,
    required this.currentOrder,
    required this.orderChanged,
    required this.inserted,
    required this.deleted,
    required this.rewritten,
  });
}

class _HistoryWindowDiff {
  final List<String> moved;
  final List<String> pruned;

  const _HistoryWindowDiff({required this.moved, required this.pruned});
}

/// Active messages provider scoped to a specific chatId
final chatMessagesProvider =
    StateNotifierProvider.family<
      ChatSessionNotifier,
      List<ChatMessage>,
      String
    >((ref, chatId) {
      final repository = ref.watch(chatRepositoryProvider);
      return ChatSessionNotifier(repository, ref, chatId);
    });
