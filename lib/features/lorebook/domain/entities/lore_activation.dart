import 'package:freezed_annotation/freezed_annotation.dart';
import 'lore_entry.dart';

part 'lore_activation.freezed.dart';
part 'lore_activation.g.dart';

@freezed
class LoreActivation with _$LoreActivation {
  const factory LoreActivation({
    required LoreEntry entry,
    required List<String> matchedKeywords,
    required int tokensConsumed,
    required bool isExcluded,
    required String exclusionReason, // "disabled", "budget exhausted", "not matched", "lower priority"
  }) = _LoreActivation;

  factory LoreActivation.fromJson(Map<String, dynamic> json) => _$LoreActivationFromJson(json);
}
