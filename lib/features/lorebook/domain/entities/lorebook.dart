import 'package:freezed_annotation/freezed_annotation.dart';

part 'lorebook.freezed.dart';
part 'lorebook.g.dart';

@freezed
class Lorebook with _$Lorebook {
  const factory Lorebook({
    required String id,
    required String name,
    required String description,
    required String? characterId, // null represents global lorebook
    @Default(true) bool enabled,
    required DateTime createdAt,
  }) = _Lorebook;

  factory Lorebook.fromJson(Map<String, dynamic> json) => _$LorebookFromJson(json);
}
