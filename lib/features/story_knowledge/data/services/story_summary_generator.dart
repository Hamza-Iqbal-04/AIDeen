import '../../../memory/domain/repositories/memory_repository.dart';
import '../../../model_backend/domain/repositories/model_repository.dart';

class StorySummaryGenerator {
  final ModelRepository modelRepo;
  final MemoryRepository memoryRepo;

  StorySummaryGenerator({
    required this.modelRepo,
    required this.memoryRepo,
  });
}
