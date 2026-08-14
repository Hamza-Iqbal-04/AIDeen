import 'package:meta/meta.dart';
import '../../../chat/data/models/prompt_assembler.dart';
import 'retrieval_report.dart';
import 'entity_resolver_state.dart';
import '../strategies/knowledge_retrieval_strategy.dart';

@immutable
class GenerationSnapshot {
  final String finalPrompt;
  final String systemSection;
  final String historySection;
  final String storyKnowledgeSection;
  final String lorebookSection;
  final String memorySection;

  final DateTime generationTimestamp;
  final String modelName;
  final int contextSize;
  final int dynamicBudget;
  final int loreBudgetUsed;

  final PromptAssemblerResult assemblerResult;
  final RetrievalReport retrievalReport;
  final List<RetrievedEntry> injectedKnowledge;
  
  final int totalPromptTokens;
  final int systemTokens;
  final int historyTokens;
  final int knowledgeTokens;
  final int memoryTokens;
  
  final List<InjectedEntry> finalPackedEntries;
  final EntityResolverState? entityResolverState;
  final String promptPrefixDiffAudit;

  int get storyKnowledgeTokens => retrievalReport.storyKnowledgeTokens;
  int get lorebookTokens => retrievalReport.lorebookTokens;

  const GenerationSnapshot({
    required this.finalPrompt,
    required this.systemSection,
    required this.historySection,
    required this.storyKnowledgeSection,
    required this.lorebookSection,
    required this.memorySection,
    required this.generationTimestamp,
    required this.modelName,
    required this.contextSize,
    required this.dynamicBudget,
    required this.loreBudgetUsed,
    required this.assemblerResult,
    required this.retrievalReport,
    required this.injectedKnowledge,
    required this.totalPromptTokens,
    required this.systemTokens,
    required this.historyTokens,
    required this.knowledgeTokens,
    required this.memoryTokens,
    required this.finalPackedEntries,
    this.entityResolverState,
    this.promptPrefixDiffAudit = '',
  });

  factory GenerationSnapshot.fromAssemblerResult({
    required PromptAssemblerResult result,
    required String modelName,
    required int contextSize,
    required int memoryTokens,
    String promptPrefixDiffAudit = '',
  }) {
    return GenerationSnapshot(
      finalPrompt: result.prompt,
      systemSection: result.systemSection,
      historySection: result.historySection,
      storyKnowledgeSection: result.storyKnowledgeSection,
      lorebookSection: result.lorebookSection,
      memorySection: result.memorySection,
      generationTimestamp: DateTime.now(),
      modelName: modelName,
      contextSize: contextSize,
      dynamicBudget: result.retrievalReport.dynamicBudget,
      loreBudgetUsed: result.retrievalReport.lorebookTokens,
      assemblerResult: result,
      retrievalReport: result.retrievalReport,
      injectedKnowledge: List.unmodifiable(result.injectedKnowledge),
      totalPromptTokens: result.totalPromptTokens,
      systemTokens: result.systemTokens,
      historyTokens: result.historyTokens,
      knowledgeTokens: result.knowledgeTokens,
      memoryTokens: memoryTokens,
      finalPackedEntries: List.unmodifiable(result.retrievalReport.injected),
      entityResolverState: result.retrievalReport.entityResolverSnapshot,
      promptPrefixDiffAudit: promptPrefixDiffAudit,
    );
  }
}
