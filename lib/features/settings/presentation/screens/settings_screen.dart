import '../../../../app.dart';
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
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../voice/presentation/providers/voice_model_download_provider.dart';
import '../../../voice/presentation/widgets/voice_model_download_sheet.dart';
import '../../../voice/domain/entities/voice_model_info.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import 'package:go_router/go_router.dart';
import '../providers/chat_defaults_provider.dart';
import '../providers/debug_mode_provider.dart';
import '../providers/use_pocket_tts_provider.dart';
import '../../../../core/privacy/presentation/providers/privacy_mode_provider.dart';
import '../../../../core/privacy/domain/entities/privacy_settings.dart';
import '../../../qdi/presentation/providers/qdi_providers.dart';
import '../../../evaluation/presentation/screens/evaluation_benchmark_screen.dart';
import '../../../prompt_engine/domain/models/islamic_model_preset.dart';
import '../../../prompt_engine/presentation/providers/prompt_engine_providers.dart';
import '../../../hardware/domain/services/device_performance_profile_service.dart';
import '../../../hardware/presentation/providers/hardware_providers.dart';
import '../../../model_backend/domain/services/mlx_inference_bridge.dart';
import '../../../model_backend/presentation/providers/backend_engine_providers.dart';
import '../../../voice/presentation/providers/voice_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Storage stats
  Map<String, _StorageInfo>? _storageInfo;
  bool _loadingStorage = false;
  bool _isTestingVoice = false;

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadStorageInfo() async {
    setState(() => _loadingStorage = true);
    try {
      final Map<String, _StorageInfo> info = {};

      final modelsDir = await FileUtils.getModelsDirectory();
      info['AI Models'] = await _getDirectoryInfo(modelsDir);

      final chatRepo = ref.read(chatRepositoryProvider);
      final chats = await chatRepo.getChats();
      info['Consultations'] = _StorageInfo(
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
      info['Knowledge Database'] = _StorageInfo(fileCount: 1, totalSizeBytes: dbSize);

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
            color: AppColors.textPrimaryOf(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.backgroundOf(context),
        shape: Border(
          bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
        actions: [
          IconButton(
            icon: Icon(
              CupertinoIcons.refresh,
              color: AppColors.textSecondaryOf(context),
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
              title: 'AI Models & Formatting Templates',
              subtitle: 'Select inference models and token alignment chat templates',
            ),
            const SizedBox(height: 8),
            _buildSettingsGroup(children: [
              const ModelPicker(),
              const SizedBox(height: 16),
              Divider(color: AppColors.borderOf(context), height: 1),
              const SizedBox(height: 16),
              _buildIslamicModelPresetsSelector(),
              const SizedBox(height: 16),
              Divider(color: AppColors.borderOf(context), height: 1),
              const SizedBox(height: 16),
              _buildModelBackendSelector(),
            ]),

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
              title: 'Hardware & Metal GPU Allocation',
              subtitle: 'Configure device RAM tier, Metal GPU offload layers, and thread allocation',
            ),
            const SizedBox(height: 8),
            _buildSettingsGroup(children: [
              _buildDeviceMemoryTierSelector(),
              const SizedBox(height: 16),
              Divider(color: AppColors.borderOf(context), height: 1),
              const SizedBox(height: 16),
              const ModelSettingsPanel(),
            ]),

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

            // ─── Islamic Jurisprudence & Madhhab Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.book,
              title: 'Islamic Jurisprudence & Madhhab',
              subtitle: 'Configure school of thought, comparative mode, and citation policy',
            ),
            const SizedBox(height: 8),
            _buildIslamicAssistantSettingsCard(),

            const SizedBox(height: 32),

            // ─── Islamic Knowledge Packs Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.layers,
              title: 'Islamic Knowledge Packs (Offline Database)',
              subtitle: 'Canonical Quran, Sahih Hadith collections, and Tafsir datasets',
            ),
            const SizedBox(height: 8),
            _buildKnowledgePacksCard(),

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

            // ─── Appearance Section ───
            _buildSectionHeader(
              icon: CupertinoIcons.circle_lefthalf_fill,
              title: 'Appearance',
              subtitle: 'System default, clean light, or OLED dark mode',
            ),
            const SizedBox(height: 8),
            _buildAppearanceCard(),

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
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.textSecondaryOf(context), size: 14),
              const SizedBox(width: 6),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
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
    final chatDefaults = ref.watch(chatDefaultsProvider);
    final defaultsNotifier = ref.read(chatDefaultsProvider.notifier);

    return _buildSettingsGroup(
      children: [
        // Master Auto-Play Voice / TTS Toggle
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Auto-Play Spoken Guidance (TTS)', style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    'Automatically reads out assistant responses and Quran/Hadith citations.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: chatDefaults.autoPlayTts,
              activeTrackColor: AppColors.primary,
              onChanged: (val) {
                defaultsNotifier.updateAutoPlayTts(val);
              },
            ),
          ],
        ),

        const SizedBox(height: 16),
        Divider(color: AppColors.borderOf(context), height: 1),
        const SizedBox(height: 16),

        // Use PocketTTS Feature Flag
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'On-Device PocketTTS Engine',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Local neural speech synthesis for high fidelity spoken Arabic and English.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Consumer(
              builder: (context, ref, child) {
                final usePocketTts = ref.watch(usePocketTtsProvider);
                return Switch.adaptive(
                  value: usePocketTts,
                  activeTrackColor: AppColors.primary,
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
        Divider(color: AppColors.borderOf(context), height: 1),
        const SizedBox(height: 16),

        // Clean Speech Recitation Setting
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clean Speech Recitation',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Filters out markdown symbols and asterisks for smooth listening.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: chatDefaults.skipAnnotationText,
              activeTrackColor: AppColors.primary,
              onChanged: (val) {
                defaultsNotifier.updateSkipRoleplayNarration(val);
              },
            ),
          ],
        ),

        const SizedBox(height: 16),
        Divider(color: AppColors.borderOf(context), height: 1),
        const SizedBox(height: 16),

        // Active Voice Profile Selector
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Spoken Voice',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Select the voice profile used for reading Quran, Hadith, and guidance.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Consumer(
          builder: (context, ref, child) {
            final voicesAsync = ref.watch(voiceLibraryProvider);
            final customVoices = voicesAsync.valueOrNull ?? [];

            final List<DropdownMenuItem<String>> items = [
              DropdownMenuItem(
                value: 'default_voice',
                child: Text('AIDeen Natural (Default)'),
              ),
              DropdownMenuItem(
                value: 'af_bella',
                child: Text('Bella (Clear Natural Tone)'),
              ),
              DropdownMenuItem(
                value: 'am_adam',
                child: Text('Adam (Deep Natural Tone)'),
              ),
              DropdownMenuItem(
                value: 'af_sarah',
                child: Text('Sarah (Gentle Tone)'),
              ),
              DropdownMenuItem(
                value: 'am_michael',
                child: Text('Michael (Resonant Tone)'),
              ),
              ...customVoices.map((v) => DropdownMenuItem(
                    value: v.id,
                    child: Text('${v.name} (Custom)'),
                  )),
            ];

            final currentVoice = items.any((i) => i.value == chatDefaults.selectedVoiceId)
                ? chatDefaults.selectedVoiceId
                : 'default_voice';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightOf(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: currentVoice,
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceOf(context),
                      style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 14),
                      items: items,
                      onChanged: (val) {
                        if (val != null) {
                          defaultsNotifier.updateSelectedVoiceId(val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isTestingVoice
                        ? null
                        : () async {
                            setState(() => _isTestingVoice = true);
                            try {
                              await ref.read(chatVoiceServiceProvider).playProgressive(
                                    text:
                                        'As-salamu alaykum. This is your AIDeen Islamic assistant voice.',
                                    voiceId: currentVoice,
                                  );
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Voice playback notice: $e'),
                                    backgroundColor: AppColors.primary,
                                  ),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isTestingVoice = false);
                              }
                            }
                          },
                    icon: _isTestingVoice
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CupertinoActivityIndicator(color: AppColors.primary),
                          )
                        : Icon(CupertinoIcons.speaker_2_fill, size: 16),
                    label: Text(_isTestingVoice ? 'Playing Sample Voice...' : 'Test Voice Playback'),
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 16),
        Divider(color: AppColors.borderOf(context), height: 1),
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
                              color: AppColors.textMutedOf(context),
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
                          child: Text('Download'),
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
        Divider(color: AppColors.borderOf(context), height: 1),
        const SizedBox(height: 16),

        // Manage Voice Library Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/voice/library'),
            icon: Icon(CupertinoIcons.folder_open),
            label: Text('Manage Voice Library'),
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

  Widget _buildIslamicAssistantSettingsCard() {
    final profileAsync = ref.watch(activeAssistantProfileProvider);
    final repo = ref.read(assistantProfileRepositoryProvider);

    return profileAsync.when(
      data: (profile) {
        return _buildSettingsGroup(
          children: [
            // Default Madhhab dropdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jurisprudence (Madhhab)',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Default school of thought for fiqh queries.',
                        style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: AppColors.surfaceOf(context),
                      value: profile.defaultMadhhab,
                      items: [DropdownMenuItem(
                          value: 'general',
                          child: Text('General (All 4 Schools)', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'hanafi',
                          child: Text('Hanafi', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'maliki',
                          child: Text('Maliki', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'shafii',
                          child: Text('Shafi\'i', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'hanbali',
                          child: Text('Hanbali', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          repo.updateProfile(profile.copyWith(defaultMadhhab: val));
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(color: AppColors.borderOf(context), height: 1),
            const SizedBox(height: 16),

            // Perspective Mode
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perspective Mode',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Single school adherence vs cross-school comparison.',
                        style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: AppColors.surfaceOf(context),
                      value: profile.perspectiveMode,
                      items: [DropdownMenuItem(
                          value: 'general',
                          child: Text('Balanced', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'strict',
                          child: Text('Strict Single School', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'compare',
                          child: Text('Comparative Fiqh', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          repo.updateProfile(profile.copyWith(perspectiveMode: val));
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(color: AppColors.borderOf(context), height: 1),
            const SizedBox(height: 16),

            // Confidence & Humility Gate
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Epistemic Humility Gate',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'State uncertainty when no direct canonical sources are matched.',
                        style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLightOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: AppColors.surfaceOf(context),
                      value: profile.confidenceMode,
                      items: [DropdownMenuItem(
                          value: 'when_low',
                          child: Text('When Evidence is Low', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                        DropdownMenuItem(
                          value: 'always',
                          child: Text('Always Explicit', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 13)),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          repo.updateProfile(profile.copyWith(confidenceMode: val));
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => const Center(child: CupertinoActivityIndicator()),
      error: (err, _) => Text('Error loading profile: $err', style: TextStyle(color: AppColors.error)),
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
          child: Slider.adaptive(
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
            Switch.adaptive(
              value: debugMode,
              activeTrackColor: AppColors.primary,
              onChanged: (val) {
                notifier.setDebugMode(val);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Divider(color: AppColors.borderOf(context), height: 1),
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
                return Switch.adaptive(
                  value: isExperimental,
                  activeTrackColor: AppColors.primary,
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
        const SizedBox(height: 16),
        Divider(color: AppColors.borderOf(context), height: 1),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Islamic Evaluation Harness',
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Run on-device benchmark suite for Quran, Hadith, Madhhab, and Humility gating.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppColors.surfaceLightOf(context),
              borderRadius: BorderRadius.circular(8),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EvaluationBenchmarkScreen()),
                );
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.gauge, size: 16, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    'Run Benchmark',
                    style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIslamicModelPresetsSelector() {
    final activePreset = ref.watch(activeModelPresetProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chat Template & Token Alignment',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Aligns special delimiter tokens for on-device inference',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.primary.withAlpha(80), width: 0.5),
              ),
              child: Text(
                activePreset.templateType.name.toUpperCase(),
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLightOf(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: activePreset.id,
                  dropdownColor: AppColors.surfaceOf(context),
                  icon: Icon(CupertinoIcons.chevron_down, size: 16, color: AppColors.textPrimaryOf(context)),
                  items: IslamicModelPreset.presets.map((preset) {
                    return DropdownMenuItem<String>(
                      value: preset.id,
                      child: Text(
                        preset.displayName,
                        style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                  onChanged: (newId) {
                    if (newId != null) {
                      ref.read(activeModelPresetIdProvider.notifier).state = newId;
                    }
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                activePreset.description,
                style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  _buildPresetTag('Stop: ${activePreset.stopTokens.first}'),
                  _buildPresetTag('Temp: ${activePreset.defaultTemperature}'),
                  _buildPresetTag('Top-P: ${activePreset.defaultTopP}'),
                  _buildPresetTag('Context: ${activePreset.recommendedContextLength}'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPresetTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
      ),
      child: Text(
        label,
        style: AppTypography.monoSmall.copyWith(fontSize: 10, color: AppColors.textMutedOf(context)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDeviceMemoryTierSelector() {
    final activeProfile = ref.watch(activeDevicePerformanceProfileProvider);
    final activeTier = ref.watch(activeDeviceMemoryTierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Apple Silicon & Metal Hardware Profile',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Auto-calibrates Metal GPU layers and RAM headroom',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(25),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.green.withAlpha(80), width: 0.5),
              ),
              child: Text(
                '12GB METAL',
                style: AppTypography.monoSmall.copyWith(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLightOf(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<DeviceMemoryTier>(
                  isExpanded: true,
                  value: activeTier,
                  dropdownColor: AppColors.surfaceOf(context),
                  icon: Icon(CupertinoIcons.chevron_down, size: 16, color: AppColors.textPrimaryOf(context)),
                  items: DevicePerformanceProfileService.allProfiles.map((p) {
                    return DropdownMenuItem<DeviceMemoryTier>(
                      value: p.tier,
                      child: Text(
                        p.title,
                        style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                  onChanged: (newTier) {
                    if (newTier != null) {
                      ref.read(activeDeviceMemoryTierProvider.notifier).state = newTier;
                    }
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                activeProfile.description,
                style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  _buildPresetTag('GPU: ${activeProfile.gpuLayers} Layers (Metal)'),
                  _buildPresetTag('Context: ${activeProfile.contextLength}'),
                  _buildPresetTag('Threads: ${activeProfile.threads}'),
                  _buildPresetTag('Est. VRAM: ${activeProfile.estimatedVramUsageGb} GB'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModelBackendSelector() {
    final activeBackend = ref.watch(activeBackendCapabilitiesProvider);
    final activeType = ref.watch(activeModelBackendTypeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inference Execution Engine',
                    style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Select Metal GGUF, Apple MLX native bridge, or local server',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.primary.withAlpha(80), width: 0.5),
              ),
              child: Text(
                activeType == ModelBackendType.llamaCppMetal
                    ? 'LLAMA.CPP'
                    : (activeType == ModelBackendType.mlxNative ? 'APPLE MLX' : 'SERVER'),
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLightOf(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderOf(context), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<ModelBackendType>(
                  isExpanded: true,
                  value: activeType,
                  dropdownColor: AppColors.surfaceOf(context),
                  icon: Icon(CupertinoIcons.chevron_down, size: 16, color: AppColors.textPrimaryOf(context)),
                  items: MlxInferenceBridge.allBackends.map((backend) {
                    return DropdownMenuItem<ModelBackendType>(
                      value: backend.type,
                      child: Text(
                        backend.title,
                        style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                  onChanged: (newType) {
                    if (newType != null) {
                      ref.read(activeModelBackendTypeProvider.notifier).state = newType;
                    }
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                activeBackend.description,
                style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  _buildPresetTag('Metal: ${activeBackend.supportsMetalGpu ? 'On' : 'Off'}'),
                  _buildPresetTag('Quant: ${activeBackend.supportsQuantizationQ4 ? 'Q4_K_M' : 'FP16'}'),
                  _buildPresetTag('Streaming: ${activeBackend.supportsStreaming ? 'Active' : 'Buffered'}'),
                ],
              ),
            ],
          ),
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
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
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
                color: AppColors.textSecondaryOf(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.key,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
              ),
              Text(
                info.isDatabase
                    ? '${info.fileCount} entries'
                    : '${info.fileCount} ${entry.key == 'App Database' ? 'file' : 'files'}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondaryOf(context),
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
                    color: AppColors.surfaceLightOf(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderOf(context), width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<PrivacyMode>(
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceOf(context),
                      value: settings.mode,
                      items: [DropdownMenuItem(
                          value: PrivacyMode.privateOnly,
                          child: Text(
                            'Private Only (100% Offline)',
                            style: TextStyle(
                              color: AppColors.textPrimaryOf(context),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: PrivacyMode.askBeforeWeb,
                          child: Text(
                            'Ask Before Web Search',
                            style: TextStyle(
                              color: AppColors.textPrimaryOf(context),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: PrivacyMode.webEnabled,
                          child: Text(
                            'Web Enabled',
                            style: TextStyle(
                              color: AppColors.textPrimaryOf(context),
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
                if (settings.mode != PrivacyMode.privateOnly) ...[
                  const SizedBox(height: 16),
                  Divider(color: AppColors.borderOf(context), height: 1),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLightOf(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.secondary.withAlpha(80), width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(CupertinoIcons.checkmark_shield_fill, size: 16, color: AppColors.secondary),
                            const SizedBox(width: 6),
                            Text(
                              'DuckDuckGo Islamic Search Active',
                              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: AppColors.secondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '100% Free & Anonymous — No API key or account needed. Queries are automatically restricted to authentic Islamic knowledge sources.',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
                        ),
                        const SizedBox(height: 10),
                        Text('Trusted Domain Whitelist:', style: AppTypography.labelSmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            'quran.com',
                            'sunnah.com',
                            'seekersguidance.org',
                            'islamqa.info',
                            'islamweb.net',
                            'dar-alifta.org',
                            'dorar.net',
                            'binbaz.org.sa',
                          ].map((domain) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.secondary.withAlpha(50), width: 0.5),
                            ),
                            child: Text(
                              domain,
                              style: TextStyle(color: AppColors.secondary, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          )).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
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

  bool _verifyingDb = false;

  Widget _buildKnowledgePacksCard() {
    return _buildSettingsGroup(
      children: [
        _buildKnowledgePackItem(
          title: 'The Noble Qur\'an (Canonical)',
          subtitle: 'All 114 Surahs, Core Ayahs, & Translations',
          icon: CupertinoIcons.book_fill,
          status: 'Active & Verified',
          statusColor: AppColors.primary,
        ),
        Divider(color: AppColors.borderOf(context), height: 16),
        _buildKnowledgePackItem(
          title: 'Al-Arba\'in An-Nawawiyyah (40 Hadith)',
          subtitle: 'Complete 42 Authentic Prophetic Hadiths',
          icon: CupertinoIcons.doc_text_fill,
          status: 'Active & Verified',
          statusColor: AppColors.primary,
        ),
        Divider(color: AppColors.borderOf(context), height: 16),
        _buildKnowledgePackItem(
          title: 'Sahih al-Bukhari & Muslim Selections',
          subtitle: 'Foundational Hadiths on Creed & Character',
          icon: CupertinoIcons.quote_bubble_fill,
          status: 'Active & Verified',
          statusColor: AppColors.primary,
        ),
        const SizedBox(height: 16),
        Center(
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: AppColors.surfaceLightOf(context),
            borderRadius: BorderRadius.circular(10),
            onPressed: _verifyingDb
                ? null
                : () async {
                    setState(() => _verifyingDb = true);
                    try {
                      final seeder = ref.read(islamicKnowledgeSeederProvider);
                      final result = await seeder.seedIfEmpty();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Knowledge Base Verified: ${result.surahsSeeded} Surahs, ${result.ayahsSeeded} Ayahs, ${result.hadithsSeeded} Hadiths active.',
                            ),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Verification error: $e'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() => _verifyingDb = false);
                      }
                    }
                  },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_verifyingDb)
                  const CupertinoActivityIndicator(color: AppColors.primary)
                else
                  Icon(CupertinoIcons.checkmark_shield_fill, color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Text(
                  _verifyingDb ? 'Verifying...' : 'Verify Knowledge Base Integrity',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKnowledgePackItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required String status,
    required Color statusColor,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary.withAlpha(60), width: 0.5),
          ),
          child: Center(
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedOf(context),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withAlpha(25),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: statusColor.withAlpha(70), width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check, size: 12, color: statusColor),
              const SizedBox(width: 4),
              Text(
                status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppearanceCard() {
    final currentThemeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return _buildSettingsGroup(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Mode',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Select display appearance',
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            isApple
                ? CupertinoSlidingSegmentedControl<ThemeMode>(
                    groupValue: currentThemeMode,
                    backgroundColor: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                    thumbColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
                    children: {
                      ThemeMode.system: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Text('Auto', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 12)),
                      ),
                      ThemeMode.light: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Text('Light', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 12)),
                      ),
                      ThemeMode.dark: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Text('Dark', style: TextStyle(color: AppColors.textPrimaryOf(context), fontSize: 12)),
                      ),
                    },
                    onValueChanged: (val) {
                      if (val != null) {
                        ref.read(themeModeProvider.notifier).state = val;
                      }
                    },
                  )
                : SegmentedButton<ThemeMode>(
                    selected: {currentThemeMode},
                    style: SegmentedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
                      selectedBackgroundColor: AppColors.primary,
                      selectedForegroundColor: Colors.white,
                      foregroundColor: AppColors.textPrimaryOf(context),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('Auto', style: TextStyle(fontSize: 11))),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light', style: TextStyle(fontSize: 11))),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark', style: TextStyle(fontSize: 11))),
                    ],
                    onSelectionChanged: (val) {
                      if (val.isNotEmpty) {
                        ref.read(themeModeProvider.notifier).state = val.first;
                      }
                    },
                  ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _buildSettingsGroup(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderOf(context), width: 0.5),
              ),
              child: Icon(
                CupertinoIcons.book,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AIDeen',
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                  ),
                ),
                Text(
                  'v1.0.0 · Private Islamic AI',
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Your private, on-device Islamic AI assistant. '
          'Fully offline, powered by verified Quran & Hadith retrieval with scholarly jurisprudence.',
          style: TextStyle(
            color: AppColors.textSecondaryOf(context),
            fontSize: 13,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Divider(color: AppColors.borderOf(context), height: 1, thickness: 0.5),
        const SizedBox(height: 8),
        _buildInfoRow('Engine', 'llama.cpp (via llama_cpp_dart)'),
        _buildInfoRow('Database', 'SQLite (via Drift) - aideen.sqlite'),
        _buildInfoRow('Framework', 'Flutter + Riverpod'),
        _buildInfoRow('Knowledge', '114 Surahs, Core Ayahs, 40 Hadith Nawawi'),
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
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedOf(context)),
          ),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryOf(context),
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
