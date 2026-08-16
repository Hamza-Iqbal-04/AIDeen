import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/utils/file_utils.dart';
import '../../../model_backend/presentation/widgets/model_picker.dart';
import '../../../model_backend/presentation/widgets/model_settings_panel.dart';
import '../../../model_backend/presentation/widgets/sampling_settings_panel.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../characters/presentation/providers/character_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../lorebook/presentation/providers/lorebook_providers.dart';
import '../../../voice/presentation/providers/voice_model_download_provider.dart';
import '../../../voice/presentation/widgets/voice_model_download_sheet.dart';
import '../../../../features/voice/domain/entities/voice_model_info.dart';
import 'package:go_router/go_router.dart';
import '../providers/chat_defaults_provider.dart';
import '../providers/debug_mode_provider.dart';
import '../providers/use_pocket_tts_provider.dart';
import '../../../../core/privacy/presentation/providers/privacy_mode_provider.dart';
import '../../../../core/privacy/domain/entities/privacy_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Storage stats
  Map<String, _StorageInfo>? _storageInfo;
  bool _loadingStorage = false;

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  Future<void> _loadStorageInfo() async {
    setState(() => _loadingStorage = true);
    try {
      final Map<String, _StorageInfo> info = {};

      final modelsDir = await FileUtils.getModelsDirectory();
      info['Models'] = await _getDirectoryInfo(modelsDir);

      // Query database counts
      final charRepo = ref.read(characterRepositoryProvider);
      final characters = await charRepo.getCharacters();
      info['Characters'] = _StorageInfo(
        fileCount: characters.length,
        totalSizeBytes: 0,
        isDatabase: true,
      );

      final loreRepo = ref.read(lorebookRepositoryProvider);
      final lorebooks = await loreRepo.getLorebooks();
      info['Lorebooks'] = _StorageInfo(
        fileCount: lorebooks.length,
        totalSizeBytes: 0,
        isDatabase: true,
      );

      final chatRepo = ref.read(chatRepositoryProvider);
      final chats = await chatRepo.getChats();
      info['Chats'] = _StorageInfo(
        fileCount: chats.length,
        totalSizeBytes: 0,
        isDatabase: true,
      );

      final exportsDir = await FileUtils.getExportsDirectory();
      info['Exports'] = await _getDirectoryInfo(exportsDir);

      // Query sqlite database file size
      final docDir = await getApplicationDocumentsDirectory();
      var dbFile = File(p.join(docDir.path, 'aideen.sqlite'));
      if (!await dbFile.exists()) {
        dbFile = File(p.join(docDir.path, 'private_tavern.sqlite'));
      }
      final dbSize = await dbFile.exists() ? await dbFile.length() : 0;
      info['App Database'] = _StorageInfo(fileCount: 1, totalSizeBytes: dbSize);

      setState(() => _storageInfo = info);
    } catch (_) {
    } finally {
      setState(() => _loadingStorage = false);
    }
  }

  Future<_StorageInfo> _getDirectoryInfo(Directory dir) async {
    if (!await dir.exists()) {
      return const _StorageInfo(fileCount: 0, totalSizeBytes: 0);
    }
    int count = 0;
    int size = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        count++;
        size += await entity.length();
      }
    }
    return _StorageInfo(fileCount: count, totalSizeBytes: size);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              CupertinoIcons.refresh,
              color: AppColors.textSecondary,
            ),
            tooltip: 'Refresh Models',
            onPressed: () {
              ref.invalidate(availableModelsProvider);
              _loadStorageInfo();
            },
          ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 100,
          ),
          children: [
            // ─── Model Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.device_desktop,
              title: 'AI Models',
              subtitle: 'Select, load and manage inference models',
            ),
            const SizedBox(height: 8),
            _buildSettingsGroup(children: [const ModelPicker()]),

            const SizedBox(height: 32),

            // ─── Voice Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.waveform,
              title: 'Voice',
              subtitle: 'Voice synthesis, models, and library management',
            ),
            const SizedBox(height: 8),
            _buildVoiceCard(),

            const SizedBox(height: 32),

            // ─── Hardware & Resources Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.gear_alt,
              title: 'Hardware & Resource Allocation',
              subtitle: 'Configure context limits, GPU layers, and CPU threads',
            ),
            const SizedBox(height: 8),
            _buildSettingsGroup(children: [const ModelSettingsPanel()]),

            const SizedBox(height: 32),

            // ─── Sampling Parameters Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.slider_horizontal_3,
              title: 'Generation & Sampling Parameters',
              subtitle:
                  'Control temperature, nucleus sampling, and repetition penalties',
            ),
            const SizedBox(height: 8),
            _buildSettingsGroup(children: [const SamplingSettingsPanel()]),

            const SizedBox(height: 32),

            // ─── Chat Defaults Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.slider_horizontal_3,
              title: 'Chat Defaults',
              subtitle: 'Default context and history management settings',
            ),
            const SizedBox(height: 8),
            _buildChatDefaultsCard(),

            const SizedBox(height: 32),

            // ─── Story Knowledge Generator Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.sparkles,
              title: 'Story Knowledge Generator',
              subtitle: 'Configure background world-state extraction',
            ),
            const SizedBox(height: 8),
            _buildStoryKnowledgeGeneratorCard(),

            const SizedBox(height: 32),

            // ─── Developer Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.hammer,
              title: 'Developer',
              subtitle:
                  'Configure diagnostics and verbose pipeline observability',
            ),
            const SizedBox(height: 8),
            _buildDeveloperCard(),

            const SizedBox(height: 32),

            // ─── Storage Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.folder,
              title: 'Storage',
              subtitle: 'Documents directory usage',
            ),
            const SizedBox(height: 8),
            _buildStorageCard(),

            const SizedBox(height: 32),

            // ─── Privacy Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.lock_shield,
              title: 'Privacy & Network',
              subtitle: 'Manage local inference and web search permissions',
            ),
            const SizedBox(height: 8),
            _buildPrivacyCard(),

            const SizedBox(height: 32),

            // ─── About Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.info,
              title: 'About',
              subtitle: 'Application information',
            ),
            const SizedBox(height: 8),
            _buildAboutCard(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildVoiceCard() {
    final voiceModelsAsync = ref.watch(voiceModelStatusProvider);

    return _buildSettingsGroup(
      children: [
        // Placeholder for future playback settings (Phase 7)
        Text('Playback Settings', style: AppTypography.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Coming soon...',
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
        ),

        const SizedBox(height: 16),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),

        // Use PocketTTS Feature Flag
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Use PocketTTS (Experimental)',
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Enable the new PocketTTS engine for zero-shot voice synthesis.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            Consumer(
              builder: (context, ref, child) {
                final usePocketTts = ref.watch(usePocketTtsProvider);
                return CupertinoSwitch(
                  value: usePocketTts,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(usePocketTtsProvider.notifier)
                        .setUsePocketTts(val);
                  },
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 16),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),

        // Skip Roleplay Narration Setting
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Skip roleplay narration (*...*)',
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Automatically sanitizes and skips TTS generation for text enclosed in asterisks.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            Consumer(
              builder: (context, ref, child) {
                final skipNarration = ref
                    .watch(chatDefaultsProvider)
                    .skipAnnotationText;
                return CupertinoSwitch(
                  value: skipNarration,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(chatDefaultsProvider.notifier)
                        .updateSkipRoleplayNarration(val);
                  },
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 16),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),

        // Voice Models
        Text('Voice Models', style: AppTypography.titleSmall),
        const SizedBox(height: 8),
        voiceModelsAsync.when(
          data: (models) {
            return Column(
              children: models.map((model) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            model.displayName,
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            '${(model.totalSizeBytes / 1024 / 1024).toStringAsFixed(1)} MB',
                            style: AppTypography.monoSmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      if (model.status == VoiceModelStatus.ready)
                        const Row(
                          children: [
                            Icon(Icons.check, color: Colors.green, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Downloaded',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                      else
                        OutlinedButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              useRootNavigator: true,
                              builder: (ctx) => VoiceModelDownloadSheet(
                                modelInfo: model,
                                onDownloadRequested: () {
                                  ref
                                      .read(voiceModelDownloadProvider.notifier)
                                      .startDownload(model.modelId);
                                },
                                onCancelRequested: () {
                                  ref
                                      .read(voiceModelDownloadProvider.notifier)
                                      .cancelDownload(model.modelId);
                                  Navigator.pop(ctx);
                                },
                              ),
                            );
                          },
                          child: const Text('Download'),
                        ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (err, stack) => Text('Error loading voice models: $err'),
        ),

        const SizedBox(height: 16),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),

        // Manage Voice Library Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/voice/library'),
            icon: const Icon(CupertinoIcons.folder_open),
            label: const Text('Manage Voice Library'),
          ),
        ),
      ],
    );
  }

  Widget _buildChatDefaultsCard() {
    final chatDefaults = ref.watch(chatDefaultsProvider);
    final notifier = ref.read(chatDefaultsProvider.notifier);

    return _buildSettingsGroup(
      children: [
        // Free context minimum
        _buildSettingSlider(
          title: 'Free Context Reserve',
          description: 'Minimum tokens reserved for model generation output.',
          value: chatDefaults.freeContext.toDouble(),
          min: 128,
          max: 2048,
          divisions: 15,
          label: '${chatDefaults.freeContext} tokens',
          onChanged: (val) => notifier.updateFreeContext(val.round()),
        ),

        // Keep oldest count
        _buildSettingSlider(
          title: 'Keep Oldest Messages',
          description:
              'Number of earliest messages preserved during truncation for grounding context.',
          value: chatDefaults.keepOldestMessages.toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          label: '${chatDefaults.keepOldestMessages} messages',
          onChanged: (val) => notifier.updateKeepOldestMessages(val.round()),
        ),

        // Lore token budget
        _buildSettingSlider(
          title: 'Lore Token Budget',
          description:
              'Maximum tokens allocated to lorebook entries in the prompt.',
          value: chatDefaults.loreBudget.toDouble(),
          min: 256,
          max: 4096,
          divisions: 15,
          label: '${chatDefaults.loreBudget} tokens',
          onChanged: (val) => notifier.updateLoreBudget(val.round()),
        ),

        // Memory token budget
        _buildSettingSlider(
          title: 'Memory Token Budget',
          description: 'Maximum tokens allocated to persistent memory entries.',
          value: chatDefaults.memoryBudget.toDouble(),
          min: 128,
          max: 2048,
          divisions: 15,
          label: '${chatDefaults.memoryBudget} tokens',
          onChanged: (val) => notifier.updateMemoryBudget(val.round()),
        ),

        // Recent history limit
        _buildSettingSlider(
          title: 'Recent History Limit',
          description:
              'Number of recent turns preserved in context before dynamic retrieval starts packing entries.',
          value: chatDefaults.recentHistoryLimit.toDouble(),
          min: 5,
          max: 100,
          divisions: 19,
          label: '${chatDefaults.recentHistoryLimit} turns',
          onChanged: (val) => notifier.updateRecentHistoryLimit(val.round()),
        ),

        // Entity TTL
        _buildSettingSlider(
          title: 'Entity TTL',
          description:
              'Number of conversational turns an active entity remains relevant without being explicitly named.',
          value: chatDefaults.entityTtl.toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          label: '${chatDefaults.entityTtl} turns',
          onChanged: (val) => notifier.updateEntityTtl(val.round()),
        ),
      ],
    );
  }

  Widget _buildStoryKnowledgeGeneratorCard() {
    final chatDefaults = ref.watch(chatDefaultsProvider);
    final notifier = ref.read(chatDefaultsProvider.notifier);
    final availableModelsAsync = ref.watch(availableModelsProvider);

    return _buildSettingsGroup(
      children: [
        // Model Provider selection
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Model Provider',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Use the active chat model or a dedicated background model.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  dropdownColor: AppColors.surface,
                  value: chatDefaults.skModelProvider,
                  items: const [
                    DropdownMenuItem<String>(
                      value: 'active_chat',
                      child: Text(
                        'Active Chat Model',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    DropdownMenuItem<String>(
                      value: 'dedicated',
                      child: Text(
                        'Dedicated Model',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      notifier.updateSkModelProvider(val);
                    }
                  },
                ),
              ),
            ),
          ],
        ),

        if (chatDefaults.skModelProvider == 'dedicated') ...[
          const SizedBox(height: 16),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 16),
          // Dedicated Model ID selection
          const Text(
            'Dedicated Model Select:',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 6),
          availableModelsAsync.when(
            data: (models) {
              if (models.isEmpty) {
                return const Text(
                  'No GGUF models downloaded. Download GGUF models to select a dedicated background extractor.',
                  style: TextStyle(color: AppColors.error, fontSize: 12),
                );
              }

              // Find matching or default to empty
              final currentVal =
                  models.any((m) => m.path == chatDefaults.skDedicatedModelId)
                  ? chatDefaults.skDedicatedModelId
                  : (models.isNotEmpty ? models.first.path : '');

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    value: currentVal.isEmpty ? null : currentVal,
                    items: models.map((m) {
                      return DropdownMenuItem<String>(
                        value: m.path,
                        child: Text(
                          m.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        notifier.updateSkDedicatedModelId(val);
                      }
                    },
                  ),
                ),
              );
            },
            loading: () => const Center(child: CupertinoActivityIndicator()),
            error: (err, stack) => Text(
              'Error loading GGUF models: $err',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],

        const SizedBox(height: 16),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),

        // Batch Size Slider
        _buildSettingSlider(
          title: 'Extraction Batch Size',
          description:
              'Number of truncated messages to accumulate before running a background extraction.',
          value: chatDefaults.skBatchSize.toDouble(),
          min: 1,
          max: 50,
          divisions: 49,
          label: '${chatDefaults.skBatchSize} messages',
          onChanged: (val) => notifier.updateSkBatchSize(val.round()),
        ),

        // Compaction Threshold Slider
        _buildSettingSlider(
          title: 'Compaction Threshold',
          description:
              'Token count at which a Living State entry triggers compaction.',
          value: chatDefaults.skCompactionThreshold.toDouble(),
          min: 100,
          max: 800,
          divisions: 70,
          label: 'Compact above ${chatDefaults.skCompactionThreshold} tokens',
          onChanged: (val) {
            final int newVal = val.round();
            notifier.updateSkCompactionThreshold(newVal);
            if (chatDefaults.skCompactionTarget >= newVal) {
              notifier.updateSkCompactionTarget(newVal - 10);
            }
          },
        ),

        // Compaction Target Slider
        _buildSettingSlider(
          title: 'Compaction Target',
          description: 'Token count target for a compacted entry.',
          value: chatDefaults.skCompactionTarget.toDouble(),
          min: 50,
          max: 600,
          divisions: 55,
          label: 'Target ≤ ${chatDefaults.skCompactionTarget} tokens',
          onChanged: (val) {
            final int newVal = val.round();
            if (newVal >= chatDefaults.skCompactionThreshold) {
              notifier.updateSkCompactionTarget(
                chatDefaults.skCompactionThreshold - 10,
              );
            } else {
              notifier.updateSkCompactionTarget(newVal);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSettingSlider({
    required String title,
    required String description,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String label,
    required void Function(double)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(title, style: AppTypography.titleSmall)),
            Text(
              label,
              style: AppTypography.monoSmall.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(description, style: AppTypography.bodySmall),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildDeveloperCard() {
    final debugMode = ref.watch(debugModeProvider);
    final notifier = ref.read(debugModeProvider.notifier);

    return _buildSettingsGroup(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Debug Mode', style: AppTypography.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    'Enable verbose generation pipeline and prompt assembly logging to DevTools console.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            CupertinoSwitch(
              value: debugMode,
              activeColor: AppColors.primary,
              onChanged: (val) {
                notifier.setDebugMode(val);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Experimental Prompt Layout',
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Places dynamic Story Knowledge after conversation history to benchmark KV cache performance.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            Consumer(
              builder: (context, ref, child) {
                final isExperimental = ref
                    .watch(chatDefaultsProvider)
                    .experimentalPromptLayout;
                return CupertinoSwitch(
                  value: isExperimental,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(chatDefaultsProvider.notifier)
                        .updateExperimentalPromptLayout(val);
                  },
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStorageCard() {
    if (_loadingStorage) {
      return _buildSettingsGroup(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0),
            child: Center(child: CupertinoActivityIndicator()),
          ),
        ],
      );
    }

    if (_storageInfo == null) {
      return _buildSettingsGroup(
        children: [
          Text(
            'Unable to load storage info.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      );
    }

    return _buildSettingsGroup(
      children: _storageInfo!.entries.map((entry) {
        final info = entry.value;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(
                _getStorageIcon(entry.key),
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.key,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                info.isDatabase
                    ? '${info.fileCount} entries'
                    : '${info.fileCount} ${entry.key == 'App Database' ? 'file' : 'files'}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 80,
                child: Text(
                  info.isDatabase ? '—' : _formatBytes(info.totalSizeBytes),
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrivacyCard() {
    final privacyAsync = ref.watch(privacySettingsProvider);
    final notifier = ref.read(privacySettingsProvider.notifier);

    return _buildSettingsGroup(
      children: [
        privacyAsync.when(
          data: (settings) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Privacy Mode', style: AppTypography.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            'Control if AIDeen can connect to the internet for web searches.',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<PrivacyMode>(
                      isExpanded: true,
                      dropdownColor: AppColors.surface,
                      value: settings.mode,
                      items: const [
                        DropdownMenuItem(
                          value: PrivacyMode.privateOnly,
                          child: Text(
                            'Private Only (100% Offline)',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: PrivacyMode.askBeforeWeb,
                          child: Text(
                            'Ask Before Web Search',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: PrivacyMode.webEnabled,
                          child: Text(
                            'Web Enabled',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) notifier.updateMode(val);
                      },
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CupertinoActivityIndicator()),
          error: (e, st) => Text(
            'Error loading privacy settings',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    return _buildSettingsGroup(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                CupertinoIcons.lock_shield,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Deen',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'v1.0.0-alpha',
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'A premium local AI roleplay application. '
          'Fully offline, powered by llama.cpp. '
          'Your characters, your models, your privacy.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 8),
        _buildInfoRow('Engine', 'llama.cpp (via llama_cpp_dart)'),
        _buildInfoRow('Database', 'SQLite (via Drift)'),
        _buildInfoRow('Framework', 'Flutter + Riverpod'),
        _buildInfoRow('License', 'Personal Use'),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          ),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStorageIcon(String name) {
    switch (name) {
      case 'Models':
        return CupertinoIcons.device_desktop;
      case 'Characters':
        return CupertinoIcons.person_2;
      case 'Lorebooks':
        return CupertinoIcons.book;
      case 'Chats':
        return CupertinoIcons.chat_bubble_2;
      case 'Exports':
        return CupertinoIcons.share_up;
      case 'App Database':
        return CupertinoIcons.circle_grid_hex;
      default:
        return CupertinoIcons.folder;
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

class _StorageInfo {
  final int fileCount;
  final int totalSizeBytes;
  final bool isDatabase;

  const _StorageInfo({
    required this.fileCount,
    required this.totalSizeBytes,
    this.isDatabase = false,
  });
}
