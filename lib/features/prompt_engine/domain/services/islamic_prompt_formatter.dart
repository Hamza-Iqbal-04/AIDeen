import '../models/islamic_model_preset.dart';

class ChatMessageTurn {
  final String role; // 'user' or 'assistant'
  final String content;

  const ChatMessageTurn({required this.role, required this.content});
}

class IslamicPromptFormatter {
  /// Formats the complete prompt with system guidelines, canonical evidence,
  /// and conversation history using model-native chat tokens.
  static String format({
    required String systemPrompt,
    String? evidenceBlock,
    List<ChatMessageTurn> conversationHistory = const [],
    required String currentUserMessage,
    ChatTemplateType templateType = ChatTemplateType.llama3,
  }) {
    final fullSystemContent = StringBuffer(systemPrompt.trim());
    if (evidenceBlock != null && evidenceBlock.trim().isNotEmpty) {
      fullSystemContent.writeln('\n\n${evidenceBlock.trim()}');
    }

    switch (templateType) {
      case ChatTemplateType.llama3:
        return _formatLlama3(
          systemContent: fullSystemContent.toString(),
          history: conversationHistory,
          currentUserMessage: currentUserMessage,
        );

      case ChatTemplateType.chatml:
        return _formatChatML(
          systemContent: fullSystemContent.toString(),
          history: conversationHistory,
          currentUserMessage: currentUserMessage,
        );

      case ChatTemplateType.mistral:
        return _formatMistral(
          systemContent: fullSystemContent.toString(),
          history: conversationHistory,
          currentUserMessage: currentUserMessage,
        );

      case ChatTemplateType.gemma:
        return _formatGemma(
          systemContent: fullSystemContent.toString(),
          history: conversationHistory,
          currentUserMessage: currentUserMessage,
        );

      case ChatTemplateType.phi3:
        return _formatPhi3(
          systemContent: fullSystemContent.toString(),
          history: conversationHistory,
          currentUserMessage: currentUserMessage,
        );

      case ChatTemplateType.raw:
        return _formatRaw(
          systemContent: fullSystemContent.toString(),
          history: conversationHistory,
          currentUserMessage: currentUserMessage,
        );
    }
  }

  static String _formatLlama3({
    required String systemContent,
    required List<ChatMessageTurn> history,
    required String currentUserMessage,
  }) {
    final buffer = StringBuffer();
    buffer.write('<|begin_of_text|>');
    buffer.write('<|start_header_id|>system<|end_header_id|>\n\n');
    buffer.write(systemContent.trim());
    buffer.write('<|eot_id|>');

    for (final turn in history) {
      final role = turn.role == 'assistant' ? 'assistant' : 'user';
      buffer.write('<|start_header_id|>$role<|end_header_id|>\n\n');
      buffer.write(turn.content.trim());
      buffer.write('<|eot_id|>');
    }

    buffer.write('<|start_header_id|>user<|end_header_id|>\n\n');
    buffer.write(currentUserMessage.trim());
    buffer.write('<|eot_id|>');
    buffer.write('<|start_header_id|>assistant<|end_header_id|>\n\n');

    return buffer.toString();
  }

  static String _formatChatML({
    required String systemContent,
    required List<ChatMessageTurn> history,
    required String currentUserMessage,
  }) {
    final buffer = StringBuffer();
    buffer.write('<|im_start|>system\n');
    buffer.write(systemContent.trim());
    buffer.write('\n<|im_end|>\n');

    for (final turn in history) {
      final role = turn.role == 'assistant' ? 'assistant' : 'user';
      buffer.write('<|im_start|>$role\n');
      buffer.write(turn.content.trim());
      buffer.write('\n<|im_end|>\n');
    }

    buffer.write('<|im_start|>user\n');
    buffer.write(currentUserMessage.trim());
    buffer.write('\n<|im_end|>\n');
    buffer.write('<|im_start|>assistant\n');

    return buffer.toString();
  }

  static String _formatMistral({
    required String systemContent,
    required List<ChatMessageTurn> history,
    required String currentUserMessage,
  }) {
    final buffer = StringBuffer();
    buffer.write('<s>[INST] ');
    buffer.write(systemContent.trim());
    buffer.write('\n\n');

    for (int i = 0; i < history.length; i++) {
      final turn = history[i];
      if (turn.role == 'user') {
        buffer.write(turn.content.trim());
        buffer.write(' [/INST] ');
      } else {
        buffer.write(turn.content.trim());
        buffer.write(' </s><s>[INST] ');
      }
    }

    buffer.write(currentUserMessage.trim());
    buffer.write(' [/INST]');

    return buffer.toString();
  }

  static String _formatGemma({
    required String systemContent,
    required List<ChatMessageTurn> history,
    required String currentUserMessage,
  }) {
    final buffer = StringBuffer();

    // Gemma 2 places system prompt inside initial user turn
    buffer.write('<start_of_turn>user\n');
    buffer.write(systemContent.trim());
    buffer.write('\n\n');

    for (final turn in history) {
      final role = turn.role == 'assistant' ? 'model' : 'user';
      if (turn.role == 'assistant') {
        buffer.write('<start_of_turn>model\n');
        buffer.write(turn.content.trim());
        buffer.write('<end_of_turn>\n');
      } else {
        buffer.write('<start_of_turn>user\n');
        buffer.write(turn.content.trim());
        buffer.write('<end_of_turn>\n');
      }
    }

    buffer.write(currentUserMessage.trim());
    buffer.write('<end_of_turn>\n');
    buffer.write('<start_of_turn>model\n');

    return buffer.toString();
  }

  static String _formatPhi3({
    required String systemContent,
    required List<ChatMessageTurn> history,
    required String currentUserMessage,
  }) {
    final buffer = StringBuffer();
    buffer.write('<|system|>\n');
    buffer.write(systemContent.trim());
    buffer.write('<|end|>\n');

    for (final turn in history) {
      final role = turn.role == 'assistant' ? 'assistant' : 'user';
      buffer.write('<|$role|>\n');
      buffer.write(turn.content.trim());
      buffer.write('<|end|>\n');
    }

    buffer.write('<|user|>\n');
    buffer.write(currentUserMessage.trim());
    buffer.write('<|end|>\n');
    buffer.write('<|assistant|>\n');

    return buffer.toString();
  }

  static String _formatRaw({
    required String systemContent,
    required List<ChatMessageTurn> history,
    required String currentUserMessage,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('### System:');
    buffer.writeln(systemContent.trim());
    buffer.writeln();

    for (final turn in history) {
      final role = turn.role == 'assistant' ? 'Assistant' : 'User';
      buffer.writeln('### $role:');
      buffer.writeln(turn.content.trim());
      buffer.writeln();
    }

    buffer.writeln('### User:');
    buffer.writeln(currentUserMessage.trim());
    buffer.writeln();
    buffer.write('### Assistant:\n');

    return buffer.toString();
  }
}
