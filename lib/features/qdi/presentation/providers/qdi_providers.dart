import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../data/repositories/islamic_knowledge_repository.dart';
import '../../data/services/islamic_knowledge_seeder.dart';

final islamicKnowledgeSeederProvider = Provider<IslamicKnowledgeSeeder>((ref) {
  final db = ref.watch(databaseProvider);
  return IslamicKnowledgeSeeder(db);
});

final islamicKnowledgeRepositoryProvider = Provider<IslamicKnowledgeRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return IslamicKnowledgeRepositoryImpl(db);
});
