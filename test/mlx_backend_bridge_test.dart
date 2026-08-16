import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:aideen/database/app_database.dart';
import 'package:aideen/features/qdi/data/repositories/islamic_knowledge_repository.dart';
import 'package:aideen/features/qdi/data/services/islamic_knowledge_seeder.dart';
import 'package:aideen/features/model_backend/domain/services/mlx_inference_bridge.dart';
import 'package:aideen/features/prompt_engine/domain/models/islamic_model_preset.dart';
import 'package:aideen/features/prompt_engine/domain/services/islamic_prompt_formatter.dart';
import 'package:aideen/features/prompt_engine/domain/services/islamic_context_pruner.dart';
import 'package:aideen/features/prompt_engine/domain/services/evidence_block_builder.dart';
import 'package:aideen/features/prompt_engine/data/strategies/hybrid_islamic_retrieval_strategy.dart';
import 'package:aideen/features/prompt_engine/domain/models/retrieval_context.dart';
import 'package:aideen/features/lorebook/domain/repositories/lorebook_repository.dart';
import 'package:aideen/features/story_knowledge/domain/repositories/story_knowledge_repository.dart';
import 'package:aideen/features/lorebook/domain/entities/lorebook.dart';
import 'package:aideen/features/lorebook/domain/entities/lore_entry.dart';
import 'package:aideen/features/story_knowledge/domain/entities/story_knowledge.dart';

class _FakeLoreRepo implements LorebookRepository {
  @override
  Future<List<Lorebook>> getLorebooks({String? characterId}) async => [];
  @override
  Future<List<LoreEntry>> getLoreEntries(String bookId) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value([]);
}

class _FakeSkRepo implements StoryKnowledgeRepository {
  @override
  Future<List<StoryKnowledge>> getEntries(String chatId) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value([]);
}

void main() {
  group('Phase 14: MLX Backend Bridge & End-to-End Pipeline Tests', () {
    late AppDatabase db;
    late IslamicKnowledgeRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await IslamicKnowledgeSeeder(db).seedIfEmpty();
      repo = IslamicKnowledgeRepositoryImpl(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('MlxInferenceBridge provides catalog of supported inference backends', () {
      final backends = MlxInferenceBridge.allBackends;

      expect(backends.length, equals(3));
      expect(backends.any((b) => b.type == ModelBackendType.llamaCppMetal), isTrue);
      expect(backends.any((b) => b.type == ModelBackendType.mlxNative), isTrue);
      expect(backends.any((b) => b.type == ModelBackendType.openAiCompatible), isTrue);

      final llamaCap = MlxInferenceBridge.getCapabilities(ModelBackendType.llamaCppMetal);
      expect(llamaCap.supportsMetalGpu, isTrue);
      expect(llamaCap.supportsQuantizationQ4, isTrue);

      final mlxCap = MlxInferenceBridge.getCapabilities(ModelBackendType.mlxNative);
      expect(mlxCap.supportsMetalGpu, isTrue);
      expect(mlxCap.supportsStreaming, isTrue);
    });

    test('End-to-End Islamic Pipeline: QDI -> RRF -> Evidence Block -> Pruning -> Noor-ul-LLM Prompt', () async {
      // 1. Hybrid Retrieval
      final strategy = HybridIslamicRetrievalStrategy(
        islamicRepo: repo,
        loreRepo: _FakeLoreRepo(),
        skRepo: _FakeSkRepo(),
        isWebSearchAllowed: () async => false,
      );

      final context = RetrievalContext(
        chatId: 'test_pipeline',
        characterId: 'aideen_default',
        currentUserMessage: 'Explain Ayat al-Kursi (Quran 2:255) and its significance.',
        recentTurns: const [],
        availableBudget: 600,
      );

      final retrievedEntries = await strategy.retrieve(context);
      expect(retrievedEntries.isNotEmpty, isTrue);

      // 2. Evidence Block Assembly
      final evidenceResult = EvidenceBlockBuilder.build(
        entries: retrievedEntries,
      );
      final evidenceBlock = evidenceResult.formattedBlock;
      expect(evidenceBlock, contains('[ISLAMIC EVIDENCE'));
      expect(evidenceBlock, contains('2:255'));

      // 3. Context Pruning
      final prunedContext = IslamicContextPruner.prune(
        systemPrompt: 'You are AIDeen, an authentic Islamic AI assistant grounded in Quran and Sunnah.',
        evidenceBlock: evidenceBlock,
        conversationHistory: const [
          ChatMessageTurn(role: 'user', content: 'As-salamu alaykum'),
          ChatMessageTurn(role: 'assistant', content: 'Wa alaykumu s-salam wa rahmatullah. How can I assist you with Islamic guidance today?'),
        ],
        currentUserMessage: 'Explain Ayat al-Kursi (Quran 2:255) and its significance.',
        maxContextTokens: 8192,
      );
      expect(prunedContext.evidenceBlock, contains('2:255'));

      // 4. ChatML Model Formatting (Noor-ul-LLM / Qwen 2.5 7B Q4_K_M)
      final preset = IslamicModelPreset.findById('noor_ul_llm_qwen2_5_7b');
      expect(preset.templateType, equals(ChatTemplateType.chatml));

      final finalPrompt = IslamicPromptFormatter.format(
        systemPrompt: prunedContext.systemPrompt,
        evidenceBlock: prunedContext.evidenceBlock,
        conversationHistory: prunedContext.retainedHistory,
        currentUserMessage: prunedContext.currentUserMessage,
        templateType: preset.templateType,
      );

      expect(finalPrompt, startsWith('<|im_start|>system\nYou are AIDeen'));
      expect(finalPrompt, contains('[ISLAMIC EVIDENCE'));
      expect(finalPrompt, contains('2:255'));
      expect(finalPrompt, contains('<|im_start|>user\nAs-salamu alaykum\n<|im_end|>'));
      expect(finalPrompt, contains('<|im_start|>assistant\nWa alaykumu s-salam'));
      expect(finalPrompt, endsWith('<|im_end|>\n<|im_start|>assistant\n'));
    });
  });
}
