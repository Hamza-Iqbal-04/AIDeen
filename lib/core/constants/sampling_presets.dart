class SamplingPresets {
  SamplingPresets._();

  static const String creativeName = 'Creative';
  static const String balancedName = 'Balanced';
  static const String preciseName = 'Precise';

  static const Map<String, dynamic> creative = {
    'temperature': 1.2,
    'top_p': 0.95,
    'top_k': 40,
    'min_p': 0.05,
    'repeat_penalty': 1.1,
    'repeat_last_n': 64,
    'mirostat': 0,
    'mirostat_tau': 5.0,
    'mirostat_eta': 0.1,
  };

  static const Map<String, dynamic> balanced = {
    'temperature': 0.8,
    'top_p': 0.90,
    'top_k': 40,
    'min_p': 0.05,
    'repeat_penalty': 1.15,
    'repeat_last_n': 64,
    'mirostat': 0,
    'mirostat_tau': 5.0,
    'mirostat_eta': 0.1,
  };

  static const Map<String, dynamic> precise = {
    'temperature': 0.4,
    'top_p': 0.80,
    'top_k': 40,
    'min_p': 0.10,
    'repeat_penalty': 1.20,
    'repeat_last_n': 64,
    'mirostat': 0,
    'mirostat_tau': 5.0,
    'mirostat_eta': 0.1,
  };

  static const List<String> presetNames = [
    creativeName,
    balancedName,
    preciseName,
  ];

  static Map<String, dynamic> getPresetByName(String name) {
    switch (name) {
      case creativeName:
        return creative;
      case preciseName:
        return precise;
      case balancedName:
      default:
        return balanced;
    }
  }
}
