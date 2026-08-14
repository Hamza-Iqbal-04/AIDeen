import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/repositories/islamic_knowledge_repository.dart';

final islamicKnowledgeRepositoryProvider = Provider<IslamicKnowledgeRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return IslamicKnowledgeRepositoryImpl(db);
});
