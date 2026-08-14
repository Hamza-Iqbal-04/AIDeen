import 'package:freezed_annotation/freezed_annotation.dart';

part 'lore_entry.freezed.dart';
part 'lore_entry.g.dart';

@freezed
class LoreEntry with _$LoreEntry {
  const factory LoreEntry({
    required String id,
    required String bookId,
    required String title,
    required String content,
    required List<String> keywords,
    required List<String> secondaryKeywords,
    @Default(10) int priority,
    @Default(0) int insertionOrder,
    @Default(0) int tokenCount,
    @Default(true) bool enabled,
    @Default(false) bool isConstant,
    @Default(false) bool caseSensitive,
    @Default(false) bool wholeWord,
    @Default(false) bool useRegex,
    @Default(false) bool recursive,
    required String? characterId,
  }) = _LoreEntry;

  factory LoreEntry.fromJson(Map<String, dynamic> json) => _$LoreEntryFromJson(json);
}
