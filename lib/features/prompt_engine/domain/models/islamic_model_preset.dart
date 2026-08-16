enum ChatTemplateType {
  llama3,
  chatml,
  mistral,
  gemma,
  phi3,
  raw,
}

class IslamicModelPreset {
  final String id;
  final String displayName;
  final String description;
  final ChatTemplateType templateType;
  final List<String> stopTokens;
  final double defaultTemperature;
  final double defaultTopP;
  final double defaultRepeatPenalty;
  final int recommendedContextLength;
  final String hfModelId;

  const IslamicModelPreset({
    required this.id,
    required this.displayName,
    required this.description,
    required this.templateType,
    required this.stopTokens,
    this.defaultTemperature = 0.3, // Low temperature for canonical grounding
    this.defaultTopP = 0.9,
    this.defaultRepeatPenalty = 1.15,
    this.recommendedContextLength = 4096,
    required this.hfModelId,
  });

  static const List<IslamicModelPreset> presets = [
    IslamicModelPreset(
      id: 'noor_ul_llm_qwen2_5_7b',
      displayName: 'Noor-ul-LLM (Qwen 2.5 7B Q4_K_M)',
      description: 'Fine-tuned Islamic LLM based on Qwen 2.5 7B. Employs ChatML format (<|im_start|>, <|im_end|>) with rich Arabic and Islamic jurisprudence reasoning.',
      templateType: ChatTemplateType.chatml,
      stopTokens: ['<|im_end|>', '<|endoftext|>', '<|im_start|>'],
      defaultTemperature: 0.3,
      defaultTopP: 0.9,
      defaultRepeatPenalty: 1.15,
      recommendedContextLength: 8192,
      hfModelId: 'noor-ul-llm/qwen2.5-7b-instruct-q4km',
    ),
    IslamicModelPreset(
      id: 'llama3_2_3b_instruct',
      displayName: 'Llama 3.2 3B Instruct',
      description: 'Optimal balance of deep Islamic reasoning, Arabic script fidelity, and snappy mobile generation.',
      templateType: ChatTemplateType.llama3,
      stopTokens: ['<|eot_id|>', '<|end_of_text|>'],
      defaultTemperature: 0.3,
      defaultTopP: 0.9,
      recommendedContextLength: 4096,
      hfModelId: 'meta-llama/Llama-3.2-3B-Instruct',
    ),
    IslamicModelPreset(
      id: 'qwen2_5_1_5b_instruct',
      displayName: 'Qwen 2.5 1.5B Instruct (ChatML)',
      description: 'Outstanding multilingual Arabic Quranic tokenization and high factual recall in ChatML format.',
      templateType: ChatTemplateType.chatml,
      stopTokens: ['<|im_end|>', '<|endoftext|>'],
      defaultTemperature: 0.3,
      defaultTopP: 0.9,
      recommendedContextLength: 4096,
      hfModelId: 'Qwen/Qwen2.5-1.5B-Instruct',
    ),
    IslamicModelPreset(
      id: 'qwen2_5_3b_instruct',
      displayName: 'Qwen 2.5 3B Instruct (ChatML)',
      description: 'Exceptional Arabic morphology and comparative jurisprudence handling using ChatML delimiters.',
      templateType: ChatTemplateType.chatml,
      stopTokens: ['<|im_end|>', '<|endoftext|>'],
      defaultTemperature: 0.3,
      defaultTopP: 0.9,
      recommendedContextLength: 8192,
      hfModelId: 'Qwen/Qwen2.5-3B-Instruct',
    ),
    IslamicModelPreset(
      id: 'ministral_3b_instruct',
      displayName: 'Ministral 3B Instruct',
      description: 'Mistral formatting with [INST] ... [/INST] syntax optimized for edge devices.',
      templateType: ChatTemplateType.mistral,
      stopTokens: ['</s>', '[/INST]'],
      defaultTemperature: 0.35,
      defaultTopP: 0.9,
      recommendedContextLength: 4096,
      hfModelId: 'mistralai/Ministral-3b-instruct',
    ),
    IslamicModelPreset(
      id: 'gemma_2_2b_it',
      displayName: 'Gemma 2 2B IT',
      description: 'Google Gemma-2 format with <start_of_turn> and <end_of_turn> control tokens.',
      templateType: ChatTemplateType.gemma,
      stopTokens: ['<end_of_turn>', '<eos>'],
      defaultTemperature: 0.3,
      defaultTopP: 0.9,
      recommendedContextLength: 4096,
      hfModelId: 'google/gemma-2-2b-it',
    ),
    IslamicModelPreset(
      id: 'phi_3_5_mini',
      displayName: 'Phi 3.5 Mini 3.8B Instruct',
      description: 'Microsoft Phi-3.5 format with <|user|>, <|assistant|>, and <|system|> tags.',
      templateType: ChatTemplateType.phi3,
      stopTokens: ['<|end|>', '<|endoftext|>'],
      defaultTemperature: 0.3,
      defaultTopP: 0.9,
      recommendedContextLength: 4096,
      hfModelId: 'microsoft/Phi-3.5-mini-instruct',
    ),
  ];

  static IslamicModelPreset get defaultPreset => presets[0]; // Noor-ul-LLM (Qwen 2.5 7B)

  static IslamicModelPreset findById(String id) {
    return presets.firstWhere(
      (p) => p.id == id,
      orElse: () => defaultPreset,
    );
  }
}
