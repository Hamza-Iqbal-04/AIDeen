import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../core/constants/app_constants.dart';

class ChatDefaultsState {
  final int freeContext;
  final int keepOldestMessages;
  final int loreBudget;
  final int memoryBudget;
  final int recentHistoryLimit;
  final int entityTtl;
  final String skModelProvider;
  final String skDedicatedModelId;
  final int skBatchSize;
  final int skCompactionThreshold;
  final int skCompactionTarget;
  final bool experimentalPromptLayout;
  final bool skipAnnotationText;
  final bool autoPlayTts;
  final String selectedVoiceId;

  const ChatDefaultsState({
    required this.freeContext,
    required this.keepOldestMessages,
    required this.loreBudget,
    required this.memoryBudget,
    required this.recentHistoryLimit,
    required this.entityTtl,
    required this.skModelProvider,
    required this.skDedicatedModelId,
    required this.skBatchSize,
    required this.skCompactionThreshold,
    required this.skCompactionTarget,
    required this.experimentalPromptLayout,
    required this.skipAnnotationText,
    this.autoPlayTts = false,
    this.selectedVoiceId = 'default_voice',
  });

  ChatDefaultsState copyWith({
    int? freeContext,
    int? keepOldestMessages,
    int? loreBudget,
    int? memoryBudget,
    int? recentHistoryLimit,
    int? entityTtl,
    String? skModelProvider,
    String? skDedicatedModelId,
    int? skBatchSize,
    int? skCompactionThreshold,
    int? skCompactionTarget,
    bool? experimentalPromptLayout,
    bool? skipAnnotationText,
    bool? autoPlayTts,
    String? selectedVoiceId,
  }) {
    return ChatDefaultsState(
      freeContext: freeContext ?? this.freeContext,
      keepOldestMessages: keepOldestMessages ?? this.keepOldestMessages,
      loreBudget: loreBudget ?? this.loreBudget,
      memoryBudget: memoryBudget ?? this.memoryBudget,
      recentHistoryLimit: recentHistoryLimit ?? this.recentHistoryLimit,
      entityTtl: entityTtl ?? this.entityTtl,
      skModelProvider: skModelProvider ?? this.skModelProvider,
      skDedicatedModelId: skDedicatedModelId ?? this.skDedicatedModelId,
      skBatchSize: skBatchSize ?? this.skBatchSize,
      skCompactionThreshold: skCompactionThreshold ?? this.skCompactionThreshold,
      skCompactionTarget: skCompactionTarget ?? this.skCompactionTarget,
      experimentalPromptLayout: experimentalPromptLayout ?? this.experimentalPromptLayout,
      skipAnnotationText: skipAnnotationText ?? this.skipAnnotationText,
      autoPlayTts: autoPlayTts ?? this.autoPlayTts,
      selectedVoiceId: selectedVoiceId ?? this.selectedVoiceId,
    );
  }
}

class ChatDefaultsNotifier extends StateNotifier<ChatDefaultsState> {
  final AppDatabase _db;

  ChatDefaultsNotifier(this._db)
      : super(const ChatDefaultsState(
          freeContext: AppConstants.defaultFreeContext,
          keepOldestMessages: AppConstants.defaultKeepOldestMessages,
          loreBudget: AppConstants.defaultLoreBudget,
          memoryBudget: AppConstants.defaultMemoryBudget,
          recentHistoryLimit: 20,
          entityTtl: 5,
          skModelProvider: 'active_chat',
          skDedicatedModelId: '',
          skBatchSize: 10,
          skCompactionThreshold: 300,
          skCompactionTarget: 200,
          experimentalPromptLayout: false,
          skipAnnotationText: true,
          selectedVoiceId: 'default_voice',
        )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _db.select(_db.appSettingsTable).get();
      int freeContext = AppConstants.defaultFreeContext;
      int keepOldestMessages = AppConstants.defaultKeepOldestMessages;
      int loreBudget = AppConstants.defaultLoreBudget;
      int memoryBudget = AppConstants.defaultMemoryBudget;
      int recentHistoryLimit = 20;
      int entityTtl = 5;
      String skModelProvider = 'active_chat';
      String skDedicatedModelId = '';
      int skBatchSize = 10;
      int skCompactionThreshold = 300;
      int skCompactionTarget = 200;
      bool experimentalPromptLayout = false;
      bool skipAnnotationText = true;
      bool autoPlayTts = false;
      String selectedVoiceId = 'default_voice';

      for (final row in settings) {
        if (row.key == 'free_context') {
          freeContext = int.tryParse(row.value) ?? freeContext;
        } else if (row.key == 'keep_oldest_messages') {
          keepOldestMessages = int.tryParse(row.value) ?? keepOldestMessages;
        } else if (row.key == 'lore_budget') {
          loreBudget = int.tryParse(row.value) ?? loreBudget;
        } else if (row.key == 'memory_budget') {
          memoryBudget = int.tryParse(row.value) ?? memoryBudget;
        } else if (row.key == 'recent_history_limit') {
          recentHistoryLimit = int.tryParse(row.value) ?? recentHistoryLimit;
        } else if (row.key == 'entity_ttl') {
          entityTtl = int.tryParse(row.value) ?? entityTtl;
        } else if (row.key == 'sk_model_provider') {
          skModelProvider = row.value;
        } else if (row.key == 'sk_dedicated_model_id') {
          skDedicatedModelId = row.value;
        } else if (row.key == 'sk_batch_size') {
          skBatchSize = int.tryParse(row.value) ?? skBatchSize;
        } else if (row.key == 'sk_compaction_threshold') {
          skCompactionThreshold = int.tryParse(row.value) ?? skCompactionThreshold;
        } else if (row.key == 'sk_compaction_target') {
          skCompactionTarget = int.tryParse(row.value) ?? skCompactionTarget;
        } else if (row.key == 'experimental_prompt_layout') {
          experimentalPromptLayout = row.value == 'true';
        } else if (row.key == 'skip_roleplay_narration' || row.key == 'skip_annotation_text') {
          skipAnnotationText = row.value == 'true';
        } else if (row.key == 'auto_play_tts') {
          autoPlayTts = row.value == 'true';
        } else if (row.key == 'selected_voice_id') {
          selectedVoiceId = row.value;
        }
      }

      state = ChatDefaultsState(
        freeContext: freeContext,
        keepOldestMessages: keepOldestMessages,
        loreBudget: loreBudget,
        memoryBudget: memoryBudget,
        recentHistoryLimit: recentHistoryLimit,
        entityTtl: entityTtl,
        skModelProvider: skModelProvider,
        skDedicatedModelId: skDedicatedModelId,
        skBatchSize: skBatchSize,
        skCompactionThreshold: skCompactionThreshold,
        skCompactionTarget: skCompactionTarget,
        experimentalPromptLayout: experimentalPromptLayout,
        skipAnnotationText: skipAnnotationText,
        autoPlayTts: autoPlayTts,
        selectedVoiceId: selectedVoiceId,
      );
    } catch (_) {}
  }

  Future<void> updateFreeContext(int val) async {
    state = state.copyWith(freeContext: val);
    await _saveSetting('free_context', val.toString());
  }

  Future<void> updateKeepOldestMessages(int val) async {
    state = state.copyWith(keepOldestMessages: val);
    await _saveSetting('keep_oldest_messages', val.toString());
  }

  Future<void> updateLoreBudget(int val) async {
    state = state.copyWith(loreBudget: val);
    await _saveSetting('lore_budget', val.toString());
  }

  Future<void> updateMemoryBudget(int val) async {
    state = state.copyWith(memoryBudget: val);
    await _saveSetting('memory_budget', val.toString());
  }

  Future<void> updateRecentHistoryLimit(int val) async {
    state = state.copyWith(recentHistoryLimit: val);
    await _saveSetting('recent_history_limit', val.toString());
  }

  Future<void> updateEntityTtl(int val) async {
    state = state.copyWith(entityTtl: val);
    await _saveSetting('entity_ttl', val.toString());
  }

  Future<void> updateSkModelProvider(String val) async {
    state = state.copyWith(skModelProvider: val);
    await _saveSetting('sk_model_provider', val);
  }

  Future<void> updateSkDedicatedModelId(String val) async {
    state = state.copyWith(skDedicatedModelId: val);
    await _saveSetting('sk_dedicated_model_id', val);
  }

  Future<void> updateSkBatchSize(int val) async {
    state = state.copyWith(skBatchSize: val);
    await _saveSetting('sk_batch_size', val.toString());
  }

  Future<void> updateSkCompactionThreshold(int val) async {
    state = state.copyWith(skCompactionThreshold: val);
    await _saveSetting('sk_compaction_threshold', val.toString());
  }

  Future<void> updateSkCompactionTarget(int val) async {
    state = state.copyWith(skCompactionTarget: val);
    await _saveSetting('sk_compaction_target', val.toString());
  }

  Future<void> updateExperimentalPromptLayout(bool val) async {
    state = state.copyWith(experimentalPromptLayout: val);
    await _saveSetting('experimental_prompt_layout', val.toString());
  }

  Future<void> updateSkipRoleplayNarration(bool val) async {
    state = state.copyWith(skipAnnotationText: val);
    await _saveSetting('skip_annotation_text', val.toString());
  }

  Future<void> updateAutoPlayTts(bool val) async {
    state = state.copyWith(autoPlayTts: val);
    await _saveSetting('auto_play_tts', val.toString());
  }

  Future<void> updateSelectedVoiceId(String val) async {
    state = state.copyWith(selectedVoiceId: val);
    await _saveSetting('selected_voice_id', val);
  }

  Future<void> _saveSetting(String key, String value) async {
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
          AppSettingsTableData(key: key, value: value),
        );
  }
}

final chatDefaultsProvider =
    StateNotifierProvider<ChatDefaultsNotifier, ChatDefaultsState>((ref) {
  final db = ref.watch(databaseProvider);
  return ChatDefaultsNotifier(db);
});
