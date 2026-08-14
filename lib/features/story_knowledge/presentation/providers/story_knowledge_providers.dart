import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../entity_detection/data/repositories/chat_detected_entities_repository_impl.dart';
import '../../data/datasources/story_knowledge_local_datasource.dart';
import '../../data/repositories/story_knowledge_repository_impl.dart';
import '../../data/services/generator_queue_manager.dart';
import '../../data/services/story_knowledge_logger.dart';
import '../../data/services/story_knowledge_generator.dart';
import '../../data/services/story_knowledge_compactor.dart';
import '../../domain/entities/story_knowledge.dart';
import '../../domain/repositories/story_knowledge_repository.dart';
import '../../data/services/story_summary_generator.dart';
import '../../../memory/presentation/providers/memory_providers.dart';

final storyKnowledgeDatasourceProvider = Provider<StoryKnowledgeLocalDatasource>((ref) {
  final db = ref.watch(databaseProvider);
  return StoryKnowledgeLocalDatasource(db);
});

final storyKnowledgeRepositoryProvider = Provider<StoryKnowledgeRepository>((ref) {
  final datasource = ref.watch(storyKnowledgeDatasourceProvider);
  return StoryKnowledgeRepositoryImpl(datasource);
});

/// Watches the list of story knowledge entries for a given chat (reactive stream).
final storyKnowledgeEntriesProvider =
    StreamProvider.family<List<StoryKnowledge>, String>((ref, chatId) {
  final repo = ref.watch(storyKnowledgeRepositoryProvider);
  return repo.watchEntries(chatId);
});

/// Tracks the current status of the Story Knowledge extraction queue.
final storyKnowledgeStatusProvider = StateProvider.family<String, String>((ref, chatId) => 'Idle');

/// Tracks any specific error message that caused the SK extraction to fail.
final storyKnowledgeErrorProvider = StateProvider.family<String?, String>((ref, chatId) => null);

final generatorQueueManagerProvider = Provider<GeneratorQueueManager>((ref) {
  return GeneratorQueueManager();
});

final storyKnowledgeLoggerProvider = Provider<StoryKnowledgeLogger>((ref) {
  return StoryKnowledgeLogger();
});

final storySummaryGeneratorProvider = Provider<StorySummaryGenerator>((ref) {
  final modelRepo = ref.watch(modelRepositoryProvider);
  final memoryRepo = ref.watch(memoryRepositoryProvider);
  return StorySummaryGenerator(
    modelRepo: modelRepo,
    memoryRepo: memoryRepo,
  );
});

final storyKnowledgeGeneratorProvider = Provider<StoryKnowledgeGenerator>((ref) {
  final modelRepo = ref.watch(modelRepositoryProvider);
  final skRepo = ref.watch(storyKnowledgeRepositoryProvider);
  final logger = ref.watch(storyKnowledgeLoggerProvider);
  final queue = ref.watch(generatorQueueManagerProvider);
  final detectedEntitiesRepo = ref.watch(chatDetectedEntitiesRepositoryProvider);
  final summaryGenerator = ref.watch(storySummaryGeneratorProvider);
  return StoryKnowledgeGenerator(
    modelRepo: modelRepo,
    skRepo: skRepo,
    logger: logger,
    queueManager: queue,
    detectedEntitiesRepo: detectedEntitiesRepo,
    summaryGenerator: summaryGenerator,
  );
});

final storyKnowledgeCompactorProvider = Provider<StoryKnowledgeCompactor>((ref) {
  final modelRepo = ref.watch(modelRepositoryProvider);
  final skRepo = ref.watch(storyKnowledgeRepositoryProvider);
  final logger = ref.watch(storyKnowledgeLoggerProvider);
  final queue = ref.watch(generatorQueueManagerProvider);
  return StoryKnowledgeCompactor(
    modelRepo: modelRepo,
    skRepo: skRepo,
    logger: logger,
    queueManager: queue,
  );
});
