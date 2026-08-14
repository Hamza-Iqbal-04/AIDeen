class RetrievalWeights {
  // Signal weights — tunable without touching strategy logic
  static const int explicitCurrentEntity  = 18; // Entity named in current user message
  static const int activeConversational   = 15; // primaryEntity from EntityResolver
  static const int recentlyRetrieved      = 11; // Successfully injected on a recent turn
  static const int recentlyMentioned      =  9; // Named in recent turn text
  static const int characterIdentity      =  7; // character.name seed

  // Existing text-match weights (unchanged, kept here for reference)
  static const int currentMessageText     = 10; // Raw current message keyword match
  static const int nMinus1Turn            =  5; // N-1 turn text match
  static const int nMinus2Turn            =  2; // N-2 turn text match
  static const int nMinus3Turn            =  1; // N-3 turn text match

  // Stage 1 Relevance Ranking Engine constants
  static const int minActivationScore     =  8; // Minimum score required to enter injection candidate budget

  // Specificity (IDF / document frequency ratio) multipliers
  static const double specificMultiplier  = 1.2; // Keyword appears in <= 5% of entries (or DF == 1)
  static const double moderateMultiplier  = 1.0; // Keyword appears in 5% - 15% of entries
  static const double broadMultiplier     = 0.5; // Keyword appears in > 15% of entries (and DF > 2)

  static const double specificDfRatio     = 0.05;
  static const double broadDfRatio        = 0.15;
}
