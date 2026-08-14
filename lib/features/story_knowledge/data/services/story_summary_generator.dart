import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../memory/domain/entities/memory_entry.dart';
import '../../../memory/domain/repositories/memory_repository.dart';
import '../../../model_backend/domain/repositories/model_repository.dart';
import '../../../model_backend/domain/entities/prompt_format.dart';
import '../../../model_backend/domain/entities/sampling_params.dart';
import '../../../chat/data/models/prompt_assembler.dart';

class StorySummaryGenerator {
  final ModelRepository modelRepo;
  final MemoryRepository memoryRepo;

  StorySummaryGenerator({
    required this.modelRepo,
    required this.memoryRepo,
  });

}
