import '../../../../core/constants/app_constants.dart';
import '../entities/lore_activation.dart';
import '../entities/lore_entry.dart';
import '../repositories/lorebook_repository.dart';

class InspectLore {
  final LorebookRepository _repository;

  InspectLore(this._repository);

  /// Scans context text and returns a list of [LoreActivation] reports for all entries.
  /// Reports matched activations, plus disabled/budget-exhausted/unmatched exclusions.
  Future<List<LoreActivation>> call({
    required String? characterId,
    required String recentContextText,
    int loreBudget = AppConstants.defaultLoreBudget,
  }) async {
    final List<LoreActivation> reports = [];

    // 1. Get all active & inactive lorebooks for this character
    final books = await _repository.getLorebooks(characterId: characterId);
    if (books.isEmpty) return [];

    // 2. Fetch all entries across books
    final List<LoreEntry> allEntries = [];
    for (final book in books) {
      final entries = await _repository.getLoreEntries(book.id);
      
      // If the book itself is disabled, we treat all its entries as disabled
      if (!book.enabled) {
        for (final entry in entries) {
          reports.add(LoreActivation(
            entry: entry,
            matchedKeywords: const [],
            tokensConsumed: 0,
            isExcluded: true,
            exclusionReason: 'book disabled',
          ));
        }
        continue;
      }
      allEntries.addAll(entries);
    }

    if (allEntries.isEmpty && reports.isEmpty) return [];

    final List<LoreActivation> matchedCandidates = [];

    // 3. Scan each entry
    for (final entry in allEntries) {
      if (!entry.enabled) {
        reports.add(LoreActivation(
          entry: entry,
          matchedKeywords: const [],
          tokensConsumed: 0,
          isExcluded: true,
          exclusionReason: 'disabled',
        ));
        continue;
      }

      if (entry.isConstant) {
        matchedCandidates.add(LoreActivation(
          entry: entry,
          matchedKeywords: const ['[Always Active]'],
          tokensConsumed: entry.tokenCount,
          isExcluded: false,
          exclusionReason: '',
        ));
        continue;
      }

      if (entry.keywords.isEmpty) {
        reports.add(LoreActivation(
          entry: entry,
          matchedKeywords: const [],
          tokensConsumed: 0,
          isExcluded: true,
          exclusionReason: 'no keywords',
        ));
        continue;
      }

      final matchedPrimary = <String>[];
      for (final key in entry.keywords) {
        if (_isMatch(recentContextText, key, entry)) {
          matchedPrimary.add(key);
        }
      }

      if (matchedPrimary.isEmpty) {
        reports.add(LoreActivation(
          entry: entry,
          matchedKeywords: const [],
          tokensConsumed: 0,
          isExcluded: true,
          exclusionReason: 'not matched',
        ));
        continue;
      }

      // Check secondary keywords (selective triggering)
      if (entry.secondaryKeywords.isNotEmpty) {
        final matchedSecondary = <String>[];
        for (final secKey in entry.secondaryKeywords) {
          if (_isMatch(recentContextText, secKey, entry)) {
            matchedSecondary.add(secKey);
          }
        }

        if (matchedSecondary.isEmpty) {
          reports.add(LoreActivation(
            entry: entry,
            matchedKeywords: matchedPrimary,
            tokensConsumed: 0,
            isExcluded: true,
            exclusionReason: 'secondary not matched',
          ));
          continue;
        }

        // Add matches
        matchedCandidates.add(LoreActivation(
          entry: entry,
          matchedKeywords: [...matchedPrimary, ...matchedSecondary],
          tokensConsumed: entry.tokenCount,
          isExcluded: false,
          exclusionReason: '',
        ));
      } else {
        matchedCandidates.add(LoreActivation(
          entry: entry,
          matchedKeywords: matchedPrimary,
          tokensConsumed: entry.tokenCount,
          isExcluded: false,
          exclusionReason: '',
        ));
      }
    }

    // 4. Sort matched candidates by priority ascending (e.g. priority 1 comes before 10)
    matchedCandidates.sort((a, b) => a.entry.priority.compareTo(b.entry.priority));

    // 5. Greedily apply budget
    int currentLoreTokens = 0;
    for (final candidate in matchedCandidates) {
      if (currentLoreTokens + candidate.tokensConsumed > loreBudget) {
        reports.add(candidate.copyWith(
          isExcluded: true,
          exclusionReason: 'budget exhausted',
        ));
      } else {
        currentLoreTokens += candidate.tokensConsumed;
        reports.add(candidate);
      }
    }

    return reports;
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
      if (entry.caseSensitive) {
        return text.contains(keyword);
      } else {
        return text.toLowerCase().contains(keyword.toLowerCase());
      }
    }
  }
}
