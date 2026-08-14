import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory_entry.freezed.dart';
part 'memory_entry.g.dart';

@freezed
class MemoryEntry with _$MemoryEntry {
  const factory MemoryEntry({
    required String id,
    required String chatId,
    required String content,
    @Default(false) bool pinned,
    required int tokenCount,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _MemoryEntry;

  factory MemoryEntry.fromJson(Map<String, dynamic> json) => _$MemoryEntryFromJson(json);
}
