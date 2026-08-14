import 'dart:io';
import 'package:path/path.dart' as p;
import '../../../../core/utils/file_utils.dart';
import '../../domain/entities/story_knowledge_result.dart';

class StoryKnowledgeLogger {
  Future<void> logExtraction({
    required String chatId,
    required String prompt,
    required String response,
    StoryKnowledgeClassification? classification,
    String? stage1Status,
    String? stage2Status,
    String? stage3Status,
    int acceptedCount = 0,
    int rejectedCount = 0,
    List<String> rejectionReasons = const [],
    List<String> rejectedEntries = const [],
    String? stage5Status,
    String? error,
  }) async {
    try {
      final docs = await FileUtils.getDocumentsDirectory();
      final logDir = Directory(p.join(docs.path, 'logs'));
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }

      final file = File(p.join(logDir.path, 'story_knowledge.txt'));
      final timestamp = DateTime.now().toIso8601String();

      final buffer = StringBuffer();
      buffer.writeln('========================================');
      buffer.writeln('Timestamp: $timestamp');
      buffer.writeln('Chat ID: $chatId');
      
      if (classification != null) {
        buffer.writeln('Classification: ${classification.label}');
      }
      
      buffer.writeln('\n[StoryKnowledge]');
      buffer.writeln('Stage 1 - Build Prompt\n${stage1Status ?? 'Skipped/Unknown'}');
      buffer.writeln('');
      buffer.writeln('Stage 2 - Model Generation\n${stage2Status ?? 'Skipped/Unknown'}');
      buffer.writeln('');
      buffer.writeln('Stage 3 - Parse Response\n${stage3Status ?? 'Skipped/Unknown'}');
      buffer.writeln('');
      
      buffer.writeln('Stage 4 - Structural Validation');
      buffer.writeln('Accepted: $acceptedCount');
      buffer.writeln('Rejected: $rejectedCount');
      if (rejectionReasons.isNotEmpty) {
        buffer.writeln('Diagnostics:');
        for (final reason in rejectionReasons) {
          buffer.writeln(reason);
        }
      }
      buffer.writeln('');
      
      buffer.writeln('Stage 5 - Database Write\n${stage5Status ?? 'Skipped/Unknown'}');
      buffer.writeln('');

      buffer.writeln('--- PROMPT ---');
      buffer.writeln(prompt.trim());
      buffer.writeln('--- RESPONSE ---');
      buffer.writeln(response.trim());
      if (error != null) {
        buffer.writeln('--- ERROR ---');
        buffer.writeln(error);
      }
      buffer.writeln('========================================\n');

      await file.writeAsString(buffer.toString(), mode: FileMode.append);
    } catch (e) {
      // Fail-silent in production
      print('Failed to write story knowledge log: $e');
    }
  }
}
