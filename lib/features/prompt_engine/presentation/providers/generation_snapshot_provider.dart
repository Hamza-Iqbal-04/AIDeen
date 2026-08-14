import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/generation_snapshot.dart';

/// Retains the single immutable GenerationSnapshot for each chat session.
/// Populated during inference before model.generate() begins.
final generationSnapshotProvider =
    StateProvider.family<GenerationSnapshot?, String>((ref, chatId) => null);
