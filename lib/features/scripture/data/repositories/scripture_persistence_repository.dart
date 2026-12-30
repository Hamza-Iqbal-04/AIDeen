import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../database/app_database.dart';

@immutable
class ScriptureReadingPosition {
  final int surahId;
  final String surahName;
  final int ayahNumber;
  final int updatedAtMs;

  const ScriptureReadingPosition({
    required this.surahId,
    required this.surahName,
    required this.ayahNumber,
    required this.updatedAtMs,
  });

  Map<String, dynamic> toJson() => {
        'surahId': surahId,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'updatedAtMs': updatedAtMs,
      };

  factory ScriptureReadingPosition.fromJson(Map<String, dynamic> json) {
    return ScriptureReadingPosition(
      surahId: (json['surahId'] as num?)?.toInt() ?? 1,
      surahName: json['surahName'] as String? ?? 'Al-Fatihah',
      ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 1,
      updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}

@immutable
class ScriptureBookmark {
  final int surahId;
  final String surahName;
  final int ayahNumber;
  final String arabicText;
  final String englishText;
  final int savedAtMs;

  const ScriptureBookmark({
    required this.surahId,
    required this.surahName,
    required this.ayahNumber,
    required this.arabicText,
    required this.englishText,
    required this.savedAtMs,
  });

  String get referenceKey => '$surahId:$ayahNumber';

  Map<String, dynamic> toJson() => {
        'surahId': surahId,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'arabicText': arabicText,
        'englishText': englishText,
        'savedAtMs': savedAtMs,
      };

  factory ScriptureBookmark.fromJson(Map<String, dynamic> json) {
    return ScriptureBookmark(
      surahId: (json['surahId'] as num?)?.toInt() ?? 1,
      surahName: json['surahName'] as String? ?? 'Al-Fatihah',
      ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 1,
      arabicText: json['arabicText'] as String? ?? '',
      englishText: json['englishText'] as String? ?? '',
      savedAtMs: (json['savedAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScripturePersistenceRepository {
  static const String _lastReadKey = 'scripture_last_read_v1';
  static const String _bookmarksKey = 'scripture_bookmarks_v1';

  final AppDatabase _db;

  ScripturePersistenceRepository(this._db);

  Future<ScriptureReadingPosition?> loadLastRead() async {
    try {
      final row = await (_db.select(_db.appSettingsTable)
            ..where((t) => t.key.equals(_lastReadKey)))
          .getSingleOrNull();
      if (row == null) return null;
      final json = jsonDecode(row.value) as Map<String, dynamic>;
      return ScriptureReadingPosition.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastRead(ScriptureReadingPosition pos) async {
    try {
      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: _lastReadKey,
              value: jsonEncode(pos.toJson()),
            ),
          );
    } catch (_) {}
  }

  Future<List<ScriptureBookmark>> loadBookmarks() async {
    try {
      final row = await (_db.select(_db.appSettingsTable)
            ..where((t) => t.key.equals(_bookmarksKey)))
          .getSingleOrNull();
      if (row == null) return const [];
      final decoded = jsonDecode(row.value) as List<dynamic>;
      return decoded
          .map((e) => ScriptureBookmark.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveBookmarks(List<ScriptureBookmark> bookmarks) async {
    try {
      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: _bookmarksKey,
              value: jsonEncode(bookmarks.map((b) => b.toJson()).toList()),
            ),
          );
    } catch (_) {}
  }
}
