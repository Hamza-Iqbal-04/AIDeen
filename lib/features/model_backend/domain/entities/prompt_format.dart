import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum(valueField: 'value')
enum PromptFormat {
  chatML('chatML', 'ChatML'),
  llama3('llama3', 'Llama 3'),
  llama2('llama2', 'Llama 2'),
  alpaca('alpaca', 'Alpaca'),
  mistral('mistral', 'Mistral'),
  custom('custom', 'Custom (Jinja)'),
  unknown('unknown', 'Unknown');

  final String value;
  final String displayName;

  const PromptFormat(this.value, this.displayName);
}
