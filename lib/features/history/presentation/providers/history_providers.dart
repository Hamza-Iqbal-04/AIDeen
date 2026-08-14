import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/services/truncation_service.dart';
import '../../data/services/compression_service.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import '../../domain/usecases/truncate_history.dart';
import '../../domain/usecases/compress_history.dart';
import '../../domain/usecases/manage_summary.dart';

/// Provides the truncation service with configurable parameters.
final truncationServiceProvider = Provider<TruncationService>((ref) {
  final chatDefaults = ref.watch(chatDefaultsProvider);
  return TruncationService(
    keepOldestCount: chatDefaults.keepOldestMessages,
    minFreeContext: chatDefaults.freeContext,
  );
});

/// Provides the compression service wired to the model backend.
final compressionServiceProvider = Provider<CompressionService>((ref) {
  final modelRepo = ref.watch(modelRepositoryProvider);
  return CompressionService(modelRepository: modelRepo);
});

final truncateHistoryProvider = Provider<TruncateHistory>((ref) {
  final truncationService = ref.watch(truncationServiceProvider);
  return TruncateHistory(truncationService);
});

final compressHistoryProvider = Provider<CompressHistory>((ref) {
  final compressionService = ref.watch(compressionServiceProvider);
  return CompressHistory(compressionService);
});

final manageSummaryProvider = Provider<ManageSummary>((ref) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  final compressHistory = ref.watch(compressHistoryProvider);
  return ManageSummary(
    chatRepository: chatRepository,
    compressHistory: compressHistory,
  );
});
