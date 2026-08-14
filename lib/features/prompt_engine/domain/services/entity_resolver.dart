import '../models/entity_resolver_state.dart';

class EntityResolver {
  EntityResolverState _state = const EntityResolverState();
  Map<String, String> _entityIndex = {};
  final Map<String, RegExp> _regexCache = {};
  Map<String, int> _keywordDf = {};
  int _totalActiveLoreEntries = 0;

  EntityResolverState get state => _state;
  Map<String, String> get entityIndex => _entityIndex;
  Map<String, int> get keywordDf => _keywordDf;
  int get totalActiveLoreEntries => _totalActiveLoreEntries;

  void setState(EntityResolverState newState) {
    _state = newState;
  }

  void setEntityIndex(Map<String, String> newIndex) {
    _entityIndex = newIndex;
    _regexCache.clear();
  }

  void setKeywordStatistics(Map<String, int> df, int totalEntries) {
    _keywordDf = df;
    _totalActiveLoreEntries = totalEntries;
  }

  /// Called once per turn, BEFORE retrieval, with the current user message.
  void updatePreRetrieval(String currentUserMessage, int entityTtl) {
    final explicitEntities = extractEntities(currentUserMessage);

    if (explicitEntities.isNotEmpty) {
      // Explicit entity found in current message -> becomes primary
      final primary = explicitEntities.first;
      
      // Prepend to recentlyMentioned ring buffer (max 5, unique)
      final updatedMentioned = _updateRingBuffer(_state.recentlyMentioned, explicitEntities);

      _state = _state.copyWith(
        primaryEntity: primary,
        clearPrimary: false,
        turnsSincePrimaryMention: 0,
        recentlyMentioned: updatedMentioned,
      );
    } else {
      // No explicit entity found
      final nextTurns = _state.turnsSincePrimaryMention + 1;
      if (nextTurns >= entityTtl) {
        // Hard expiry: primaryEntity = null.
        // Neither recentlyRetrieved nor recentlyMentioned is promoted to primary.
        _state = _state.copyWith(
          clearPrimary: true,
          turnsSincePrimaryMention: 0,
        );
      } else {
        _state = _state.copyWith(
          turnsSincePrimaryMention: nextTurns,
        );
      }
    }
  }

  /// Called AFTER generation completes, with assistant reply text and injected titles.
  void updatePostGeneration(String assistantReplyText, List<String> injectedLoreTitles) {
    // Scan assistant reply text against entity index -> append matches to recentlyMentioned
    final replyEntities = extractEntities(assistantReplyText);
    final updatedMentioned = _updateRingBuffer(_state.recentlyMentioned, replyEntities);

    // Prepend injected titles to recentlyRetrieved (max 5, unique)
    final updatedRetrieved = _updateRingBuffer(_state.recentlyRetrieved, injectedLoreTitles);

    _state = _state.copyWith(
      recentlyMentioned: updatedMentioned,
      recentlyRetrieved: updatedRetrieved,
    );
  }

  /// Extracts structured lorebook entity titles mentioned in text.
  List<String> extractEntities(String text) {
    if (text.isEmpty || _entityIndex.isEmpty) return const [];
    
    // Sort keys by length descending so longer phrases match before substrings (e.g., "John Dunphy" before "John")
    final keys = _entityIndex.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    final Set<String> foundTitles = {};

    for (final kw in keys) {
      final targetTitle = _entityIndex[kw];
      // Ignore __character__ sentinel when resolving named entities
      if (targetTitle == null || targetTitle == '__character__') continue;

      if (_isWordMatch(text, kw)) {
        foundTitles.add(targetTitle);
      }
    }

    return foundTitles.toList();
  }

  List<String> _updateRingBuffer(List<String> current, List<String> toAdd) {
    if (toAdd.isEmpty) return current;
    final List<String> result = [];
    // Add new items first
    for (final item in toAdd) {
      if (!result.contains(item)) {
        result.add(item);
      }
    }
    // Then add existing items
    for (final item in current) {
      if (!result.contains(item)) {
        result.add(item);
      }
    }
    // Keep max 5
    if (result.length > 5) {
      return result.sublist(0, 5);
    }
    return result;
  }

  bool _isWordMatch(String text, String keyword) {
    if (keyword.isEmpty) return false;
    RegExp? cached = _regexCache[keyword];
    if (cached == null) {
      final pattern = '\\b${RegExp.escape(keyword)}\\b';
      try {
        cached = RegExp(pattern, caseSensitive: false);
        _regexCache[keyword] = cached;
      } catch (_) {
        return text.toLowerCase().contains(keyword.toLowerCase());
      }
    }
    return cached.hasMatch(text);
  }
}
