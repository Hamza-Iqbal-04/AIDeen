import '../../../lorebook/domain/repositories/lorebook_repository.dart';
import '../../../lorebook/domain/entities/lore_entry.dart';
import '../../../story_knowledge/domain/repositories/story_knowledge_repository.dart';
import '../../../story_knowledge/domain/entities/story_knowledge.dart';
import '../../domain/models/retrieval_context.dart';
import '../../domain/models/retrieval_weights.dart';
import '../../domain/strategies/knowledge_retrieval_strategy.dart';

import 'dart:developer' as developer;

class KeywordMatchingStrategy implements KnowledgeRetrievalStrategy {
  final LorebookRepository loreRepo;
  final StoryKnowledgeRepository skRepo;

  // Developer mode for detailed retrieval tracing
  static const bool debugRetrieval = true;
  
  final Map<String, RegExp> _regexCache = {};

  KeywordMatchingStrategy({
    required this.loreRepo,
    required this.skRepo,
  });

  @override
  String get name => 'KeywordMatching';

  @override
  Future<List<RetrievedEntry>> retrieve(RetrievalContext context) async {
    // 1. Fetch active lore entries
    final books = await loreRepo.getLorebooks(characterId: context.characterId);
    final activeBooks = books.where((b) => b.enabled).toList();
    final List<LoreEntry> loreEntries = [];
    for (final book in activeBooks) {
      final entries = await loreRepo.getLoreEntries(book.id);
      loreEntries.addAll(entries.where((e) => e.enabled));
    }

    // 2. Fetch all story knowledge entries
    final skEntries = await skRepo.getEntries(context.chatId);

    // 3. Score all entries
    final List<RetrievedEntry> results = [];

    if (debugRetrieval) {
      developer.log('--- START LORE RETRIEVAL TRACE ---', name: 'RetrievalTrace');
      developer.log('Context (Current User Msg): "${context.currentUserMessage}"', name: 'RetrievalTrace');
    }

    for (final entry in loreEntries) {
      int baseScore = 0;
      double specMult = 1.0;
      String? matchedKeyword;
      String? matchReason;
      String origin = 'standard';

      if (entry.isConstant) {
        baseScore = 1000;
        matchReason = 'Constant entry (always active)';
        origin = 'constant';
      } else {
        final result = _calculateLoreScore(entry, context);
        baseScore = result.score;
        matchedKeyword = result.matchedKeyword;
        matchReason = result.matchReason;
        origin = result.origin;
        specMult = result.specificityMultiplier;
      }

      final int finalScore = (baseScore * specMult).round();
      final bool passed = (finalScore >= RetrievalWeights.minActivationScore) || entry.isConstant;

      if (debugRetrieval && baseScore > 0) {
        developer.log('Lore Entry Match: "${entry.title}"', name: 'RetrievalTrace');
        developer.log('  -> Keywords defined: ${entry.keywords}', name: 'RetrievalTrace');
        developer.log('  -> Matched keyword: "$matchedKeyword"', name: 'RetrievalTrace');
        developer.log('  -> Match reason: "$matchReason"', name: 'RetrievalTrace');
        developer.log('  -> Base Score: $baseScore, Multiplier: ${specMult}x, Final: $finalScore (Passed: $passed)', name: 'RetrievalTrace');
      }

      if (baseScore > 0 || entry.isConstant) {
        results.add(RetrievedEntry(
          title: entry.title,
          content: entry.content,
          category: 'Lore',
          source: 'lorebook',
          score: finalScore,
          tokenCount: entry.tokenCount > 0 ? entry.tokenCount : _estimateTokens(entry.content),
          matchedKeyword: matchedKeyword,
          matchReason: matchReason,
          baseScore: baseScore,
          specificityMultiplier: specMult,
          passedThreshold: passed,
          retrievalOrigin: origin,
        ));
      }
    }

    // Score story knowledge entries
    for (final entry in skEntries) {
      final result = _calculateSkScore(entry, context);
      int baseScore = result.score;
      double specMult = result.specificityMultiplier;
      String? matchedKeyword = result.matchedKeyword;
      String? matchReason = result.matchReason;
      String origin = result.origin;

      if (entry.pinned) {
        baseScore += 100;
        matchReason = 'Pinned entry (always active)${matchReason != null ? " + $matchReason" : ""}';
        origin = 'pinned';
      }

      final int finalScore = (baseScore * specMult).round();
      final bool passed = (finalScore >= RetrievalWeights.minActivationScore) || entry.pinned;

      if (baseScore > 0 || entry.pinned) {
        results.add(RetrievedEntry(
          title: entry.title,
          content: entry.content,
          category: entry.category,
          source: 'story_knowledge',
          score: finalScore,
          tokenCount: _estimateTokens(entry.content),
          matchedKeyword: matchedKeyword,
          matchReason: matchReason,
          baseScore: baseScore,
          specificityMultiplier: specMult,
          passedThreshold: passed,
          retrievalOrigin: origin,
        ));
      }
    }

    // 4. Sort descending by score
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  _MatchResult _calculateLoreScore(LoreEntry entry, RetrievalContext context) {
    if (entry.keywords.isEmpty) return _MatchResult(0);

    // Check primary keywords matching
    _MatchResult bestPrimary = _MatchResult(0);
    for (final kw in entry.keywords) {
      final result = _getKeywordScore(kw, context,
          entryTitle: entry.title,
          caseSensitive: entry.caseSensitive,
          wholeWord: entry.wholeWord,
          useRegex: entry.useRegex);
      if (result.score > bestPrimary.score) {
        bestPrimary = result;
      }
    }

    if (bestPrimary.score == 0) return _MatchResult(0); // Primary keyword did not match

    // If primary matches, check secondary selective triggering if present
    if (entry.secondaryKeywords.isNotEmpty) {
      _MatchResult bestSecondary = _MatchResult(0);
      for (final secKw in entry.secondaryKeywords) {
        final result = _getKeywordScore(secKw, context,
            entryTitle: entry.title,
            caseSensitive: entry.caseSensitive,
            wholeWord: entry.wholeWord,
            useRegex: entry.useRegex);
        if (result.score > bestSecondary.score) {
          bestSecondary = result;
        }
      }
      if (bestSecondary.score == 0) {
        return _MatchResult(0); // Secondary keywords didn't match
      }
      // Combine scores
      return _MatchResult(
        bestPrimary.score + bestSecondary.score,
        matchedKeyword: '${bestPrimary.matchedKeyword} & ${bestSecondary.matchedKeyword}',
        matchReason: 'Primary: ${bestPrimary.matchReason} | Secondary: ${bestSecondary.matchReason}',
        origin: bestPrimary.origin,
        specificityMultiplier: bestPrimary.specificityMultiplier,
      );
    }

    return bestPrimary;
  }

  _MatchResult _calculateSkScore(StoryKnowledge entry, RetrievalContext context) {
    if (entry.keywords.isEmpty) return _MatchResult(0);

    _MatchResult bestKeyword = _MatchResult(0);
    for (final kw in entry.keywords) {
      // Default AI generated matches to case-insensitive and whole-word matching
      final result = _getKeywordScore(kw, context,
          entryTitle: entry.title,
          caseSensitive: false, wholeWord: true, useRegex: false);
      if (result.score > bestKeyword.score) {
        bestKeyword = result;
      }
    }

    if (bestKeyword.score == 0) return _MatchResult(0);

    // Additive importance weight
    final importanceBonus = switch (entry.importance) {
      Importance.critical => 20,
      Importance.high => 10,
      Importance.medium => 5,
      Importance.low => 0,
    };

    return _MatchResult(
      bestKeyword.score + importanceBonus,
      matchedKeyword: bestKeyword.matchedKeyword,
      matchReason: bestKeyword.matchReason,
      origin: bestKeyword.origin,
      specificityMultiplier: bestKeyword.specificityMultiplier,
    );
  }

  ({double multiplier, String origin}) _evaluateSpecificity(String keyword, RetrievalContext context) {
    final int df = context.keywordDf[keyword.trim().toLowerCase()] ?? 1;
    final int total = context.totalActiveLoreEntries;
    if (total == 0) return (multiplier: RetrievalWeights.moderateMultiplier, origin: 'specific_keyword');

    final double ratio = df / total;
    if (df == 1 || ratio <= RetrievalWeights.specificDfRatio) {
      return (multiplier: RetrievalWeights.specificMultiplier, origin: 'specific_keyword');
    } else if (ratio > RetrievalWeights.broadDfRatio && df > 2) {
      return (multiplier: RetrievalWeights.broadMultiplier, origin: 'broad_keyword');
    } else {
      return (multiplier: RetrievalWeights.moderateMultiplier, origin: 'moderate_keyword');
    }
  }

  _MatchResult _getKeywordScore(
    String keyword,
    RetrievalContext context, {
    String? entryTitle,
    required bool caseSensitive,
    required bool wholeWord,
    required bool useRegex,
  }) {
    if (keyword.isEmpty) return _MatchResult(0);

    String truncate(String text) => text.length > 50 ? '${text.substring(0, 50).replaceAll('\n', ' ')}...' : text.replaceAll('\n', ' ');

    final bool Function(String text) matchesKw = (text) => _isMatch(
          text,
          keyword,
          caseSensitive: caseSensitive,
          wholeWord: wholeWord,
          useRegex: useRegex,
        );

    final bool Function(String title) matchesTitle = (title) {
      if (entryTitle == null) return false;
      if (title.trim().toLowerCase() == entryTitle.trim().toLowerCase()) return true;
      return false;
    };

    // Priority 1: Explicit entity detected in current user message (Weight = 18)
    if (context.extractedEntities != null && context.extractedEntities!.any(matchesTitle)) {
      return _MatchResult(
        RetrievalWeights.explicitCurrentEntity,
        matchedKeyword: keyword,
        matchReason: 'Explicit entity detected in current message',
        origin: 'explicit_entity',
      );
    }

    // Priority 2: Active conversational entity (Weight = 15)
    if (context.activeConversationalEntity != null && matchesTitle(context.activeConversationalEntity!)) {
      return _MatchResult(
        RetrievalWeights.activeConversational,
        matchedKeyword: keyword,
        matchReason: 'Active conversational entity: "${context.activeConversationalEntity}"',
        origin: 'active_entity',
      );
    }

    // Priority 3: Recently retrieved entities (Weight = 11)
    if (context.recentlyRetrievedEntities.any(matchesTitle)) {
      return _MatchResult(
        RetrievalWeights.recentlyRetrieved,
        matchedKeyword: keyword,
        matchReason: 'Recently retrieved entity',
        origin: 'recently_retrieved',
      );
    }

    // Priority 4: Recently mentioned entities (Weight = 9)
    if (context.recentlyMentionedEntities.any(matchesTitle)) {
      return _MatchResult(
        RetrievalWeights.recentlyMentioned,
        matchedKeyword: keyword,
        matchReason: 'Recently mentioned entity',
        origin: 'recently_mentioned',
      );
    }

    // Priority 5: Character identity seed (Weight = 7)
    if (context.characterSeeds.any((seed) => matchesKw(seed) || (entryTitle != null && seed.toLowerCase() == entryTitle.toLowerCase()))) {
      return _MatchResult(
        RetrievalWeights.characterIdentity,
        matchedKeyword: keyword,
        matchReason: 'Character identity seed match',
        origin: 'character_identity',
      );
    }

    // Priority 6: Check current message text (Weight = 10)
    if (matchesKw(context.currentUserMessage)) {
      final spec = _evaluateSpecificity(keyword, context);
      return _MatchResult(
        RetrievalWeights.currentMessageText,
        matchedKeyword: keyword,
        matchReason: 'Matched current user message: "${truncate(context.currentUserMessage)}"',
        origin: spec.origin,
        specificityMultiplier: spec.multiplier,
      );
    }

    // Priority 7: Check N-1 turn (Weight = 5)
    if (context.recentTurns.isNotEmpty && matchesKw(context.recentTurns[0].content)) {
      final spec = _evaluateSpecificity(keyword, context);
      return _MatchResult(
        RetrievalWeights.nMinus1Turn,
        matchedKeyword: keyword,
        matchReason: 'Matched 1 turn ago: "${truncate(context.recentTurns[0].content)}"',
        origin: spec.origin,
        specificityMultiplier: spec.multiplier,
      );
    }

    // Priority 8: Check N-2 turn (Weight = 2)
    if (context.recentTurns.length > 1 && matchesKw(context.recentTurns[1].content)) {
      final spec = _evaluateSpecificity(keyword, context);
      return _MatchResult(
        RetrievalWeights.nMinus2Turn,
        matchedKeyword: keyword,
        matchReason: 'Matched 2 turns ago: "${truncate(context.recentTurns[1].content)}"',
        origin: spec.origin,
        specificityMultiplier: spec.multiplier,
      );
    }

    // Priority 9: Check N-3 turn (Weight = 1)
    if (context.recentTurns.length > 2 && matchesKw(context.recentTurns[2].content)) {
      final spec = _evaluateSpecificity(keyword, context);
      return _MatchResult(
        RetrievalWeights.nMinus3Turn,
        matchedKeyword: keyword,
        matchReason: 'Matched 3 turns ago: "${truncate(context.recentTurns[2].content)}"',
        origin: spec.origin,
        specificityMultiplier: spec.multiplier,
      );
    }

    return _MatchResult(0);
  }

  bool _isMatch(
    String text,
    String keyword, {
    required bool caseSensitive,
    required bool wholeWord,
    required bool useRegex,
  }) {
    if (keyword.isEmpty) return false;

    final cacheKey = '${useRegex ? "re:" : "kw:"}${caseSensitive ? "cs:" : "ci:"}${wholeWord ? "ww:" : "nw:"}$keyword';

    RegExp? cachedReg = _regexCache[cacheKey];

    if (cachedReg == null) {
      if (useRegex) {
        try {
          cachedReg = RegExp(
            keyword,
            caseSensitive: caseSensitive,
            multiLine: true,
          );
          _regexCache[cacheKey] = cachedReg;
        } catch (_) {
          return false;
        }
      } else {
        String pattern = RegExp.escape(keyword);
        if (wholeWord) {
          pattern = '\\b$pattern\\b';
        }
        try {
          cachedReg = RegExp(
            pattern,
            caseSensitive: caseSensitive,
          );
          _regexCache[cacheKey] = cachedReg;
        } catch (_) {
          // Fallback manual match handled below if cache fails completely
        }
      }
    }

    if (cachedReg != null) {
      return cachedReg.hasMatch(text);
    } else {
      // Fallback manual match if Regex failed to compile (very rare for non-regex paths)
      if (caseSensitive) {
        return text.contains(keyword);
      } else {
        return text.toLowerCase().contains(keyword.toLowerCase());
      }
    }
  }

  int _estimateTokens(String text) => (text.length / 4).ceil();
}

class _MatchResult {
  final int score;
  final String? matchedKeyword;
  final String? matchReason;
  final String origin;
  final double specificityMultiplier;

  _MatchResult(
    this.score, {
    this.matchedKeyword,
    this.matchReason,
    this.origin = 'standard',
    this.specificityMultiplier = 1.0,
  });
}
