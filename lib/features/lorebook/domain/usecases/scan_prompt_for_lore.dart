import '../../domain/entities/lore_entry.dart';
import '../../domain/repositories/lorebook_repository.dart';

class ScanPromptForLore {
  final LorebookRepository _repository;

  ScanPromptForLore(this._repository);

  /// Scans the recent conversation text against lore entries.
  /// Returns a list of triggered [LoreEntry] elements sorted by priority.
  Future<List<LoreEntry>> call({
    required String? characterId,
    required String recentContextText,
  }) async {
    // 1. Get all active lorebooks for this character
    final books = await _repository.getLorebooks(characterId: characterId);
    final activeBooks = books.where((b) => b.enabled).toList();
    if (activeBooks.isEmpty) return [];

    // 2. Fetch all entries across active books
    final List<LoreEntry> allEntries = [];
    for (final book in activeBooks) {
      final entries = await _repository.getLoreEntries(book.id);
      allEntries.addAll(entries.where((e) => e.enabled));
    }
    
    if (allEntries.isEmpty) return [];

    final List<LoreEntry> triggeredEntries = [];

    // 3. Scan each entry
    for (final entry in allEntries) {
      // Constant entries are ALWAYS injected regardless of keywords
      if (entry.isConstant) {
        triggeredEntries.add(entry);
        continue;
      }

      if (entry.keywords.isEmpty) {
        continue; // Non-constant entries need at least one primary keyword
      }

      bool isPrimaryMatched = false;
      for (final key in entry.keywords) {
        if (_isMatch(recentContextText, key, entry)) {
          isPrimaryMatched = true;
          break;
        }
      }

      if (isPrimaryMatched) {
        // Primary keyword matched! Now check secondary keywords (selective triggering)
        if (entry.secondaryKeywords.isNotEmpty) {
          bool isSecondaryMatched = false;
          for (final secKey in entry.secondaryKeywords) {
            if (_isMatch(recentContextText, secKey, entry)) {
              isSecondaryMatched = true;
              break;
            }
          }
          if (!isSecondaryMatched) {
            continue; // Skip because secondary keys did not match
          }
        }

        triggeredEntries.add(entry);
      }
    }

    // 4. Sort by priority ascending (e.g. priority 1 comes before 10)
    triggeredEntries.sort((a, b) => a.priority.compareTo(b.priority));
    return triggeredEntries;
  }

  bool _isMatch(String text, String keyword, LoreEntry entry) {
    if (keyword.isEmpty) return false;

    if (entry.useRegex) {
      try {
        final reg = RegExp(
          keyword,
          caseSensitive: entry.caseSensitive,
          multiLine: true,
        );
        return reg.hasMatch(text);
      } catch (_) {
        return false;
      }
    }

    String pattern = RegExp.escape(keyword);
    if (entry.wholeWord) {
      pattern = '\\b$pattern\\b';
    }

    try {
      final reg = RegExp(
        pattern,
        caseSensitive: entry.caseSensitive,
      );
      return reg.hasMatch(text);
    } catch (_) {
      // Fallback
      if (entry.caseSensitive) {
        return text.contains(keyword);
      } else {
        return text.toLowerCase().contains(keyword.toLowerCase());
      }
    }
  }
}
