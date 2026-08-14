class AppConstants {
  AppConstants._();

  // Model backend defaults
  static const int defaultContextSize = 4096;
  static const int defaultThreads = 4;
  static const int defaultBatchSize = 512;
  static const int defaultGpuLayers = 32;

  // History & Context defaults
  static const int defaultFreeContext = 512; // reserved space for response generation
  static const int defaultKeepOldestMessages = 4; // number of oldest messages to preserve in truncate-middle
  static const int defaultLoreBudget = 1024; // token budget for lore entries
  static const int defaultMemoryBudget = 512; // token budget for persistent memory entries

  // File paths and directories (relative to Documents dir)
  static const String modelsDir = 'Models';
  static const String charactersDir = 'Characters';
  static const String lorebooksDir = 'Lorebooks';
  static const String chatsDir = 'Chats';
  static const String exportsDir = 'Exports';
}
