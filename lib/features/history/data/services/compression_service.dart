import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/entities/history_summary.dart';
import '../../../model_backend/domain/repositories/model_repository.dart';
import '../../../model_backend/domain/entities/sampling_params.dart';

/// Generates compressed bullet-point summaries from removed messages.
///
/// Always generates a fresh summary from ALL removed messages — never
/// summarizes an existing summary to avoid information drift.
class CompressionService {
  final ModelRepository _modelRepository;

  const CompressionService({required ModelRepository modelRepository})
      : _modelRepository = modelRepository;

  /// The compression prompt template used to generate summaries.
  static const String _compressionPrompt = '''Summarize the following conversation history as concise factual bullet points.
Include only important events, decisions, and revelations.
Do not include opinions or analysis.
Format: one bullet point per line, starting with "• "

Conversation:
''';

  /// Generates a summary from the given removed messages.
  ///
  /// Returns the generated summary text. The caller is responsible for
  /// persisting this as a [HistorySummary].
  ///
  /// If the model is not loaded, returns a placeholder summary.
  Future<String> generateSummary({
    required List<ChatMessage> removedMessages,
  }) async {
    if (!_modelRepository.isLoaded) {
      // Fallback: create a simple manual summary without the model
      return _buildFallbackSummary(removedMessages);
    }

    // Build the prompt with clean System -> User -> Assistant separation
    final promptBuffer = StringBuffer();
    promptBuffer.write('<|im_start|>system\n');
    promptBuffer.write('You are a summary generator. Summarize the conversation history as concise factual bullet points.\n'
        'Include only important events, decisions, and revelations.\n'
        'Do not include opinions or analysis.\n'
        'Format: one bullet point per line, starting with "• "\n');
    promptBuffer.write('<|im_end|>\n');

    promptBuffer.write('<|im_start|>user\n');
    promptBuffer.write('Conversation to summarize:\n');
    for (final msg in removedMessages) {
      final role = msg.role == 'assistant' ? 'Character' : 'User';
      promptBuffer.write('$role: ${msg.content}\n\n');
    }
    promptBuffer.write('<|im_end|>\n');

    promptBuffer.write('<|im_start|>assistant\n');

    final prompt = promptBuffer.toString();

    // Generate summary using the model
    final buffer = StringBuffer();
    final samplingParams = const SamplingParams(
      temperature: 0.3,
      topP: 0.9,
      minP: 0.05,
      repeatPenalty: 1.1,
      presetName: 'Summary',
    );

    await for (final chunk in _modelRepository.generate(prompt, samplingParams)) {
      buffer.write(chunk);
    }

    String summary = buffer.toString().trim();
    
    // Clean up conversational filler, assistant prefixes, and hallucinations
    summary = summary.replaceAll(RegExp(r'^(you are a helpful assistant\.?|assistant:?|system:?)\s*', caseSensitive: false), '');
    summary = summary.replaceAll(RegExp(r'^here is a (concise )?summary of the conversation:?\s*', caseSensitive: false), '');
    summary = summary.replaceAll(RegExp(r'^here are the key events:?\s*', caseSensitive: false), '');
    summary = summary.trim();

    return summary.isNotEmpty ? summary : _buildFallbackSummary(removedMessages);
  }

  /// Counts the tokens in the given summary text.
  Future<int> countSummaryTokens(String summaryText) async {
    if (!_modelRepository.isLoaded) {
      return summaryText.split(' ').length; // word-count fallback
    }
    return _modelRepository.countTokens(summaryText);
  }

  /// Creates a simple summary without the model by listing key actions.
  String _buildFallbackSummary(List<ChatMessage> messages) {
    final buffer = StringBuffer();
    // Take first sentence of each message as a crude summary
    int count = 0;
    for (final msg in messages) {
      if (count >= 10) break; // Cap at 10 bullet points
      final content = msg.content.trim();
      if (content.isEmpty) continue;

      // Get first sentence or first 100 chars
      final firstSentence = content.contains('.')
          ? content.substring(0, content.indexOf('.') + 1)
          : (content.length > 100 ? '${content.substring(0, 100)}...' : content);

      final role = msg.role == 'assistant' ? 'Character' : 'User';
      buffer.write('• $role: $firstSentence\n');
      count++;
    }
    return buffer.toString().trim();
  }
}
