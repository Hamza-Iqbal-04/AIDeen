import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/features/prompt_engine/domain/models/islamic_model_preset.dart';
import 'package:aideen/features/prompt_engine/domain/services/islamic_prompt_formatter.dart';

void main() {
  group('Phase 12: Islamic Model Presets & Prompt Formatting Alignment Tests', () {
    test('IslamicModelPreset provides complete catalog of leading edge AI architectures', () {
      final presets = IslamicModelPreset.presets;

      expect(presets.length, greaterThanOrEqualTo(6));
      expect(presets.any((p) => p.templateType == ChatTemplateType.llama3), isTrue);
      expect(presets.any((p) => p.templateType == ChatTemplateType.chatml), isTrue);
      expect(presets.any((p) => p.templateType == ChatTemplateType.mistral), isTrue);
      expect(presets.any((p) => p.templateType == ChatTemplateType.gemma), isTrue);
      expect(presets.any((p) => p.templateType == ChatTemplateType.phi3), isTrue);

      final noorUlLlm = IslamicModelPreset.findById('noor_ul_llm_qwen2_5_7b');
      expect(noorUlLlm.displayName, contains('Noor-ul-LLM'));
      expect(noorUlLlm.templateType, equals(ChatTemplateType.chatml));
      expect(noorUlLlm.stopTokens, contains('<|im_end|>'));
      expect(IslamicModelPreset.defaultPreset.id, equals('noor_ul_llm_qwen2_5_7b'));

      final llama3Preset = IslamicModelPreset.findById('llama3_2_3b_instruct');
      expect(llama3Preset.stopTokens, contains('<|eot_id|>'));
      expect(llama3Preset.defaultTemperature, equals(0.3));

      final qwenPreset = IslamicModelPreset.findById('qwen2_5_3b_instruct');
      expect(qwenPreset.templateType, equals(ChatTemplateType.chatml));
      expect(qwenPreset.stopTokens, contains('<|im_end|>'));
    });

    test('IslamicPromptFormatter formats Llama 3 special tokens and embeds evidence block', () {
      final formatted = IslamicPromptFormatter.format(
        systemPrompt: 'You are AIDeen, an authentic Islamic AI assistant.',
        evidenceBlock: '[CANONICAL ISLAMIC EVIDENCE]\n[Quran 2:255] Allahu la ilaha illa Huwa...',
        conversationHistory: const [
          ChatMessageTurn(role: 'user', content: 'As-salamu alaykum'),
          ChatMessageTurn(role: 'assistant', content: 'Wa alaykumu s-salam wa rahmatullah.'),
        ],
        currentUserMessage: 'Explain Ayat al-Kursi.',
        templateType: ChatTemplateType.llama3,
      );

      expect(formatted, startsWith('<|begin_of_text|><|start_header_id|>system<|end_header_id|>'));
      expect(formatted, contains('You are AIDeen, an authentic Islamic AI assistant.'));
      expect(formatted, contains('[CANONICAL ISLAMIC EVIDENCE]'));
      expect(formatted, contains('[Quran 2:255] Allahu la ilaha illa Huwa...'));
      expect(formatted, contains('<|eot_id|><|start_header_id|>user<|end_header_id|>\n\nAs-salamu alaykum<|eot_id|>'));
      expect(formatted, contains('<|start_header_id|>assistant<|end_header_id|>\n\nWa alaykumu s-salam wa rahmatullah.<|eot_id|>'));
      expect(formatted, endsWith('<|start_header_id|>user<|end_header_id|>\n\nExplain Ayat al-Kursi.<|eot_id|><|start_header_id|>assistant<|end_header_id|>\n\n'));
    });

    test('IslamicPromptFormatter formats ChatML (Qwen 2.5) tokens and evidence block', () {
      final formatted = IslamicPromptFormatter.format(
        systemPrompt: 'You are AIDeen.',
        evidenceBlock: '[CANONICAL ISLAMIC EVIDENCE]\n[Hadith Bukhari #1] Actions are by intentions',
        conversationHistory: const [],
        currentUserMessage: 'What is Hadith 1?',
        templateType: ChatTemplateType.chatml,
      );

      expect(formatted, startsWith('<|im_start|>system\nYou are AIDeen.'));
      expect(formatted, contains('[Hadith Bukhari #1] Actions are by intentions'));
      expect(formatted, contains('<|im_end|>\n<|im_start|>user\nWhat is Hadith 1?\n<|im_end|>\n<|im_start|>assistant\n'));
    });

    test('IslamicPromptFormatter formats Mistral/Ministral [INST] token blocks', () {
      final formatted = IslamicPromptFormatter.format(
        systemPrompt: 'You are AIDeen.',
        evidenceBlock: '[CANONICAL ISLAMIC EVIDENCE]\n[Quran 5:6]',
        conversationHistory: const [],
        currentUserMessage: 'Does touching a spouse break wudu?',
        templateType: ChatTemplateType.mistral,
      );

      expect(formatted, startsWith('<s>[INST] You are AIDeen.'));
      expect(formatted, contains('[Quran 5:6]'));
      expect(formatted, endsWith('Does touching a spouse break wudu? [/INST]'));
    });

    test('IslamicPromptFormatter formats Gemma 2 turn tokens', () {
      final formatted = IslamicPromptFormatter.format(
        systemPrompt: 'You are AIDeen.',
        evidenceBlock: null,
        conversationHistory: const [
          ChatMessageTurn(role: 'user', content: 'Salam'),
          ChatMessageTurn(role: 'assistant', content: 'Walaykum salam'),
        ],
        currentUserMessage: 'How to make wudu?',
        templateType: ChatTemplateType.gemma,
      );

      expect(formatted, startsWith('<start_of_turn>user\nYou are AIDeen.'));
      expect(formatted, contains('<start_of_turn>model\nWalaykum salam<end_of_turn>'));
      expect(formatted, endsWith('How to make wudu?<end_of_turn>\n<start_of_turn>model\n'));
    });

    test('IslamicPromptFormatter formats Microsoft Phi-3.5 token tags', () {
      final formatted = IslamicPromptFormatter.format(
        systemPrompt: 'You are AIDeen.',
        evidenceBlock: null,
        conversationHistory: const [],
        currentUserMessage: 'Explain Ramadan.',
        templateType: ChatTemplateType.phi3,
      );

      expect(formatted, startsWith('<|system|>\nYou are AIDeen.<|end|>'));
      expect(formatted, contains('<|user|>\nExplain Ramadan.<|end|>'));
      expect(formatted, endsWith('<|assistant|>\n'));
    });
  });
}
