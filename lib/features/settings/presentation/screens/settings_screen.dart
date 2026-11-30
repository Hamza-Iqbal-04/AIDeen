import '../../../../app.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/utils/file_utils.dart';
import '../../../../core/privacy/presentation/providers/privacy_mode_provider.dart';
import '../../../../core/privacy/domain/entities/privacy_settings.dart';
import '../../../model_backend/presentation/widgets/model_picker.dart';
import '../../../model_backend/presentation/widgets/model_settings_panel.dart';
import '../../../model_backend/presentation/widgets/sampling_settings_panel.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';
import '../../../model_backend/domain/services/mlx_inference_bridge.dart';
import '../../../model_backend/presentation/providers/backend_engine_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../voice/presentation/providers/voice_model_download_provider.dart';
import '../../../voice/presentation/providers/voice_providers.dart';
import '../../../voice/presentation/widgets/voice_model_download_sheet.dart';
import '../../../voice/domain/entities/voice_model_info.dart';
import '../../../assistant/data/repositories/assistant_profile_repository.dart';
import '../../../qdi/presentation/providers/qdi_providers.dart';
import '../../../evaluation/presentation/screens/evaluation_benchmark_screen.dart';
import '../../../prompt_engine/domain/models/islamic_model_preset.dart';
import '../../../prompt_engine/presentation/providers/prompt_engine_providers.dart';
import '../../../hardware/domain/services/device_performance_profile_service.dart';
import '../../../hardware/presentation/providers/hardware_providers.dart';
import '../providers/chat_defaults_provider.dart';
import '../providers/debug_mode_provider.dart';
import '../providers/use_pocket_tts_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Map<String, _StorageInfo>? _storageInfo;
  bool _loadingStorage = false;
  bool _verifyingDb = false;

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

      final docDir = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(docDir.path, 'aideen.sqlite'));
      final dbSize = await dbFile.exists() ? await dbFile.length() : 0;
      info['Knowledge Database'] =
          _StorageInfo(fileCount: 1, totalSizeBytes: dbSize);

      if (mounted) {
        setState(() => _storageInfo = info);
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _loadingStorage = false);
      }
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
    final isDark = AppColors.isDark(context);
    final loadedModel = ref.watch(loadedModelProvider);
    final activePreset = ref.watch(activeModelPresetProvider);
    final activeBackend = ref.watch(activeBackendCapabilitiesProvider);
    final activeTierProfile = ref.watch(activeDevicePerformanceProfileProvider);
    final modelSettings = ref.watch(modelSettingsProvider);
    final sampling = ref.watch(samplingParamsProvider);
    final chatDefaults = ref.watch(chatDefaultsProvider);
    final usePocketTts = ref.watch(usePocketTtsProvider);
    final debugMode = ref.watch(debugModeProvider);
    final profileAsync = ref.watch(activeAssistantProfileProvider);
    final privacyAsync = ref.watch(privacySettingsProvider);
    final voicesAsync = ref.watch(voiceLibraryProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          maxWidth: 640,
          child: ListView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: 96 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              // Top Action Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                    ),
                    onPressed: () {
                      ref.invalidate(availableModelsProvider);
                      _loadStorageInfo();
                    },
                    child: const Text(
                      'Refresh Models',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              // Large Apple Title
              Text(
                'Settings',
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 18),

              // 1. AI Models & Formatting Templates
              _buildSectionLabel('AI Models & Formatting Templates'),
              _buildGroupedCard([
                _buildNavRow(
                  title: 'Active Model',
                  subtitle: loadedModel.isLoaded &&
                          loadedModel.activeModel != null
                      ? loadedModel.activeModel!.name
                      : 'No model loaded',
                  trailingText: 'Switch',
                  trailingColor: AppColors.primary,
                  onTap: () => _showSheet(
                    title: 'Local AI Models',
                    child: const ModelPicker(),
                  ),
                ),
                _buildDivider(),
                _buildNavRow(
                  title: 'Chat Template Preset',
                  subtitle: 'Token alignment & stop markers',
                  trailingText: activePreset.displayName,
                  onTap: _showPresetPickerSheet,
                ),
                _buildDivider(),
                _buildNavRow(
                  title: 'Inference Backend',
                  subtitle: 'Engine execution target',
                  trailingText: activeBackend.title,
                  onTap: _showBackendPickerSheet,
                ),
              ]),
              const SizedBox(height: 22),

              // 2. Voice & Neural Recitation
              _buildSectionLabel('Voice & Neural Recitation'),
              _buildGroupedCard([
                _buildSwitchRow(
                  title: 'Auto-Play Speech',
                  subtitle: 'Automatically read assistant answers',
                  value: chatDefaults.autoPlayTts,
                  onChanged: (v) => ref
                      .read(chatDefaultsProvider.notifier)
                      .updateAutoPlayTts(v),
                ),
                _buildDivider(),
                _buildSwitchRow(
                  title: 'On-Device PocketTTS Engine',
                  subtitle: 'High-quality neural speech synthesis',
                  value: usePocketTts,
                  onChanged: (v) => ref
                      .read(usePocketTtsProvider.notifier)
                      .setUsePocketTts(v),
                ),
                _buildDivider(),
                _buildSwitchRow(
                  title: 'Clean Speech Recitation',
                  subtitle: 'Ignore markdown formatting during playback',
                  value: chatDefaults.skipAnnotationText,
                  onChanged: (v) => ref
                      .read(chatDefaultsProvider.notifier)
                      .updateSkipRoleplayNarration(v),
                ),
                _buildDivider(),
                _buildNavRow(
                  title: 'Active Voice',
                  subtitle: 'Default vocal persona',
                  trailingText: _resolveVoiceName(
                    chatDefaults.selectedVoiceId,
                    voicesAsync.valueOrNull ?? const [],
                  ),
                  onTap: _showVoiceSettingsSheet,
                ),
                _buildDivider(),
                _buildActionRow(
                  label: 'Manage Voice Library (.ptvoice)',
                  color: AppColors.primary,
                  showChevron: true,
                  onTap: () => context.push('/voice/library'),
                ),
              ]),
              const SizedBox(height: 22),

              // 3. Hardware & Metal GPU Allocation
              _buildSectionLabel('Hardware & Metal GPU Allocation'),
              _buildGroupedCard([
                _buildNavRow(
                  title: 'Device RAM Tier',
                  subtitle: 'Hardware memory profile',
                  trailingText: activeTierProfile.title,
                  onTap: _showMemoryTierSheet,
                ),
                _buildDivider(),
                _buildInlineSliderRow(
                  title: 'GPU Offload Layers',
                  valueText: '${modelSettings.gpuLayers} layers',
                  value: modelSettings.gpuLayers.toDouble(),
                  min: 0,
                  max: 99,
                  divisions: 99,
                  isDark: isDark,
                  onChanged: loadedModel.isLoading
                      ? null
                      : (v) => ref.read(modelSettingsProvider.notifier).state =
                          modelSettings.copyWith(gpuLayers: v.round()),
                ),
                _buildDivider(),
                _buildInlineSliderRow(
                  title: 'Thread Allocation',
                  valueText: '${modelSettings.threads} threads',
                  value: modelSettings.threads.toDouble(),
                  min: 1,
                  max: 16,
                  divisions: 15,
                  isDark: isDark,
                  onChanged: loadedModel.isLoading
                      ? null
                      : (v) => ref.read(modelSettingsProvider.notifier).state =
                          modelSettings.copyWith(threads: v.round()),
                ),
                _buildDivider(),
                _buildNavRow(
                  title: 'Context Size & Batching',
                  subtitle: 'Maximum tokens retained in memory',
                  trailingText: '${modelSettings.contextSize} tokens',
                  onTap: () => _showSheet(
                    title: 'Context & Model Settings',
                    child: const ModelSettingsPanel(),
                  ),
                ),
              ]),
              const SizedBox(height: 22),

              // 4. Generation & Sampling
              _buildSectionLabel('Generation & Sampling'),
              _buildGroupedCard([
                _buildNavRow(
                  title: 'Sampling Preset',
                  subtitle: 'Max tokens, penalties, seed & presets',
                  trailingText: sampling.presetName,
                  onTap: () => _showSheet(
                    title: 'Generation & Sampling',
                    child: const SamplingSettingsPanel(),
                  ),
                ),
                _buildDivider(),
                _buildInlineSliderRow(
                  title: 'Temperature',
                  valueText: sampling.temperature.toStringAsFixed(2),
                  value: sampling.temperature.clamp(0.0, 2.0),
                  min: 0.0,
                  max: 2.0,
                  divisions: 40,
                  isDark: isDark,
                  onChanged: (v) =>
                      ref.read(samplingParamsProvider.notifier).state =
                          sampling.copyWith(
                    temperature: v,
                    presetName: 'Custom',
                  ),
                ),
                _buildDivider(),
                _buildInlineSliderRow(
                  title: 'Top-P (Nucleus)',
                  valueText: sampling.topP.toStringAsFixed(2),
                  value: sampling.topP.clamp(0.0, 1.0),
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                  isDark: isDark,
                  onChanged: (v) =>
                      ref.read(samplingParamsProvider.notifier).state =
                          sampling.copyWith(
                    topP: v,
                    presetName: 'Custom',
                  ),
                ),
              ]),
              const SizedBox(height: 22),

              // 5. Chat Defaults
              _buildSectionLabel('Chat Context Defaults'),
              _buildGroupedCard([
                _buildNavRow(
                  title: 'Context & Memory Budgets',
                  subtitle:
                      'Reserve ${chatDefaults.freeContext}t · Keep ${chatDefaults.keepOldestMessages} turns · History ${chatDefaults.recentHistoryLimit}',
                  trailingText: 'Configure',
                  onTap: _showChatDefaultsSheet,
                ),
              ]),
              const SizedBox(height: 22),

              // 6. Islamic Jurisprudence & Madhhab
              _buildSectionLabel('Islamic Jurisprudence & Madhhab'),
              profileAsync.when(
                data: (profile) => _buildGroupedCard([
                  _buildNavRow(
                    title: 'Jurisprudence (Madhhab)',
                    subtitle: 'Primary school for fiqh queries',
                    trailingText: _madhhabLabel(profile.defaultMadhhab),
                    onTap: () => _showMadhhabPickerSheet(profile),
                  ),
                  _buildDivider(),
                  _buildNavRow(
                    title: 'Perspective Mode',
                    subtitle: 'Single school vs. comparative',
                    trailingText: _perspectiveLabel(profile.perspectiveMode),
                    onTap: () => _showPerspectivePickerSheet(profile),
                  ),
                  _buildDivider(),
                  _buildNavRow(
                    title: 'Epistemic Humility Gate',
                    subtitle: 'Canonical verse anchor threshold',
                    trailingText: _confidenceLabel(profile.confidenceMode),
                    onTap: () => _showConfidencePickerSheet(profile),
                  ),
                ]),
                loading: () => _buildGroupedCard([
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                ]),
                error: (_, _) => _buildGroupedCard([
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Unable to load jurisprudence profile',
                      style: TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 22),

              // 7. Islamic Knowledge Packs
              _buildSectionLabel('Islamic Knowledge Packs (Offline Database)'),
              _buildGroupedCard([
                _buildPackRow(
                  title: "The Noble Qur'an (Canonical)",
                  subtitle: 'All 114 Surahs, Core Ayahs, & Translations',
                  isDark: isDark,
                ),
                _buildDivider(),
                _buildPackRow(
                  title: "Al-Arba'in An-Nawawiyyah (40 Hadith)",
                  subtitle: 'Complete 42 Authentic Prophetic Hadiths',
                  isDark: isDark,
                ),
                _buildDivider(),
                _buildPackRow(
                  title: 'Sahih al-Bukhari & Muslim Selections',
                  subtitle: 'Foundational Hadiths on Creed & Character',
                  isDark: isDark,
                ),
                _buildDivider(),
                InkWell(
                  onTap: _verifyingDb ? null : _verifyKnowledgeBase,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: _verifyingDb
                          ? const CupertinoActivityIndicator()
                          : const Text(
                              'Verify Knowledge Base Integrity',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 22),

              // 8. Developer & Diagnostics
              _buildSectionLabel('Developer & Diagnostics'),
              _buildGroupedCard([
                _buildSwitchRow(
                  title: 'Debug Mode',
                  subtitle: 'Verbose pipeline logging in DevTools',
                  value: debugMode,
                  onChanged: (v) =>
                      ref.read(debugModeProvider.notifier).setDebugMode(v),
                ),
                _buildDivider(),
                _buildSwitchRow(
                  title: 'Experimental Prompt Layout',
                  subtitle: 'Places dynamic context after history for KV cache',
                  value: chatDefaults.experimentalPromptLayout,
                  onChanged: (v) => ref
                      .read(chatDefaultsProvider.notifier)
                      .updateExperimentalPromptLayout(v),
                ),
                _buildDivider(),
                _buildNavRow(
                  title: 'Islamic Evaluation Harness',
                  subtitle: 'Run on-device theological benchmark suite',
                  trailingText: '',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EvaluationBenchmarkScreen(),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 22),

              // 9. Storage
              _buildSectionLabel('Storage'),
              _buildStorageGroup(),
              const SizedBox(height: 22),

              // 10. Privacy & Network
              _buildSectionLabel('Privacy & Network'),
              privacyAsync.when(
                data: (privacy) => _buildGroupedCard([
                  _buildNavRow(
                    title: 'Privacy Mode',
                    subtitle: 'Web evidence search permission',
                    trailingText: _privacyLabel(privacy.mode),
                    onTap: () => _showPrivacyModeSheet(privacy),
                  ),
                ]),
                loading: () => _buildGroupedCard([
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                ]),
                error: (_, _) => _buildGroupedCard([
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Unable to load privacy settings',
                      style: TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 22),

              // 11. Appearance
              _buildSectionLabel('Appearance'),
              _buildAppearanceGroup(isDark),
              const SizedBox(height: 22),

              // 12. About
              _buildAboutGroup(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.textMutedOf(context),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    final isDark = AppColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 0.5,
      thickness: 0.5,
      color: AppColors.borderOf(context),
    );
  }

  Widget _buildNavRow({
    required String title,
    String? subtitle,
    required String trailingText,
    Color? trailingColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textMutedOf(context),
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (trailingText.isNotEmpty) ...[
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      (MediaQuery.sizeOf(context).width * 0.34).clamp(96.0, 180.0),
                ),
                child: Text(
                  trailingText,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: trailingColor ?? AppColors.textMutedOf(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              CupertinoIcons.chevron_right,
              size: 14,
              color: trailingColor ?? AppColors.textMutedOf(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow({
    required String label,
    required Color color,
    bool showChevron = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (showChevron)
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: AppColors.textMutedOf(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.emerald,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildInlineSliderRow({
    required String title,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required bool isDark,
    required ValueChanged<double>? onChanged,
  }) {
    final trackColor = isDark ? Colors.white : const Color(0xFF1C1C1E);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                valueText,
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: trackColor,
              thumbColor: trackColor,
              inactiveTrackColor: AppColors.surfaceLightOf(context),
              trackHeight: 4,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackRow({
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.emerald.withValues(alpha: 0.16)
                  : const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              'Active',
              style: TextStyle(
                color: isDark ? AppColors.emerald : const Color(0xFF059669),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageGroup() {
    if (_loadingStorage) {
      return _buildGroupedCard([
        const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CupertinoActivityIndicator()),
        ),
      ]);
    }
    if (_storageInfo == null) {
      return _buildGroupedCard([
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Unable to load storage info.',
            style: TextStyle(color: AppColors.textMutedOf(context), fontSize: 13),
          ),
        ),
      ]);
    }

    final entries = _storageInfo!.entries.toList();
    return _buildGroupedCard([
      for (int i = 0; i < entries.length; i++) ...[
        if (i > 0) _buildDivider(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                entries[i].key,
                style: TextStyle(
                  color: AppColors.textPrimaryOf(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                entries[i].value.isDatabase
                    ? '${entries[i].value.fileCount} sessions'
                    : '${_formatBytes(entries[i].value.totalSizeBytes)} (${entries[i].value.fileCount} ${entries[i].value.fileCount == 1 ? 'file' : 'files'})',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    ]);
  }

  Widget _buildAppearanceGroup(bool isDark) {
    final currentThemeMode = ref.watch(themeModeProvider);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return _buildGroupedCard([
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme Mode',
                    style: TextStyle(
                      color: AppColors.textPrimaryOf(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'System, light, or OLED dark',
                    style: TextStyle(
                      color: AppColors.textMutedOf(context),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            isApple
                ? CupertinoSlidingSegmentedControl<ThemeMode>(
                    groupValue: currentThemeMode,
                    backgroundColor: isDark
                        ? const Color(0xFF2C2C2E)
                        : const Color(0xFFE5E5EA),
                    thumbColor:
                        isDark ? const Color(0xFF1C1C1E) : Colors.white,
                    children: {
                      ThemeMode.system: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          'Auto',
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ThemeMode.light: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          'Light',
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ThemeMode.dark: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          'Dark',
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(context),
                            fontSize: 12,
                          ),
                        ),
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
                      backgroundColor: isDark
                          ? const Color(0xFF2C2C2E)
                          : const Color(0xFFE5E5EA),
                      selectedBackgroundColor:
                          isDark ? Colors.white : const Color(0xFF1C1C1E),
                      selectedForegroundColor:
                          isDark ? Colors.black : Colors.white,
                      foregroundColor: AppColors.textPrimaryOf(context),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Auto', style: TextStyle(fontSize: 11)),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light', style: TextStyle(fontSize: 11)),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                    onSelectionChanged: (val) {
                      if (val.isNotEmpty) {
                        ref.read(themeModeProvider.notifier).state = val.first;
                      }
                    },
                  ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildAboutGroup(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AIDeen',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Offline, privacy-first Islamic AI assistant developed with Flutter & Dart. Grounded in canonical Quranic text and Hadith collections via on-device LLM inference and Drift SQLite store.',
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          _buildDivider(),
          const SizedBox(height: 10),
          Text(
            'Version: 1.0.0\nEngine: llama.cpp (via llamadart)\nDatabase: Drift SQLite (Schema v18)',
            style: TextStyle(
              color: isDark
                  ? const Color(0xFF636366)
                  : const Color(0xFFAEAEB2),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom Sheet Pickers & Modals (keeping settings screen compact & Apple-grade)
  // ---------------------------------------------------------------------------

  void _showSheet({required String title, required Widget child}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(ctx),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: AppColors.borderOf(ctx), width: 0.5),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(ctx),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(ctx),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          CupertinoIcons.xmark_circle_fill,
                          color: AppColors.textMutedOf(ctx),
                          size: 22,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                _buildDivider(),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showOptionPickerSheet<T>({
    required String title,
    required T currentValue,
    required List<({T value, String label, String subtitle})> options,
    required ValueChanged<T> onSelected,
  }) {
    _showSheet(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < options.length; i++) ...[
            if (i > 0) _buildDivider(),
            InkWell(
              onTap: () {
                onSelected(options[i].value);
                Navigator.pop(context);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            options[i].label,
                            style: TextStyle(
                              color: AppColors.textPrimaryOf(context),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (options[i].subtitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              options[i].subtitle,
                              style: TextStyle(
                                color: AppColors.textMutedOf(context),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (options[i].value == currentValue)
                      const Icon(
                        CupertinoIcons.checkmark_alt,
                        color: AppColors.emerald,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showPresetPickerSheet() {
    final activePreset = ref.read(activeModelPresetProvider);
    _showOptionPickerSheet<String>(
      title: 'Chat Template Preset',
      currentValue: activePreset.id,
      options: IslamicModelPreset.presets
          .map(
            (p) => (
              value: p.id,
              label: p.displayName,
              subtitle:
                  '${p.description} · Temp ${p.defaultTemperature} · Context ${p.recommendedContextLength}',
            ),
          )
          .toList(),
      onSelected: (id) {
        ref.read(activeModelPresetIdProvider.notifier).state = id;
      },
    );
  }

  void _showBackendPickerSheet() {
    final activeType = ref.read(activeModelBackendTypeProvider);
    _showOptionPickerSheet<ModelBackendType>(
      title: 'Inference Backend',
      currentValue: activeType,
      options: MlxInferenceBridge.allBackends
          .map(
            (b) => (
              value: b.type,
              label: b.title,
              subtitle: b.description,
            ),
          )
          .toList(),
      onSelected: (type) {
        ref.read(activeModelBackendTypeProvider.notifier).state = type;
      },
    );
  }

  void _showMemoryTierSheet() {
    final activeTier = ref.read(activeDeviceMemoryTierProvider);
    _showOptionPickerSheet<DeviceMemoryTier>(
      title: 'Device RAM Tier',
      currentValue: activeTier,
      options: DevicePerformanceProfileService.allProfiles
          .map(
            (p) => (
              value: p.tier,
              label: p.title,
              subtitle:
                  '${p.gpuLayers} GPU layers · ${p.contextLength} ctx · ${p.threads} threads',
            ),
          )
          .toList(),
      onSelected: (tier) {
        ref.read(activeDeviceMemoryTierProvider.notifier).state = tier;
      },
    );
  }

  void _showMadhhabPickerSheet(dynamic profile) {
    final repo = ref.read(assistantProfileRepositoryProvider);
    _showOptionPickerSheet<String>(
      title: 'Jurisprudence (Madhhab)',
      currentValue: profile.defaultMadhhab as String,
      options: const [
        (
          value: 'general',
          label: 'General (All 4 Schools)',
          subtitle: 'Balanced classical jurisprudence overview',
        ),
        (
          value: 'hanafi',
          label: 'Hanafi',
          subtitle: 'Imam Abu Hanifah methodology',
        ),
        (
          value: 'maliki',
          label: 'Maliki',
          subtitle: 'Imam Malik ibn Anas methodology',
        ),
        (
          value: 'shafii',
          label: "Shafi'i",
          subtitle: "Imam al-Shafi'i methodology",
        ),
        (
          value: 'hanbali',
          label: 'Hanbali',
          subtitle: 'Imam Ahmad ibn Hanbal methodology',
        ),
      ],
      onSelected: (val) => repo.updateProfile(profile.copyWith(defaultMadhhab: val)),
    );
  }

  void _showPerspectivePickerSheet(dynamic profile) {
    final repo = ref.read(assistantProfileRepositoryProvider);
    _showOptionPickerSheet<String>(
      title: 'Perspective Mode',
      currentValue: profile.perspectiveMode as String,
      options: const [
        (
          value: 'general',
          label: 'Balanced',
          subtitle: 'Primary school with notable consensus context',
        ),
        (
          value: 'strict',
          label: 'Strict Single School',
          subtitle: 'Adhere strictly to selected Madhhab',
        ),
        (
          value: 'compare',
          label: 'Comparative Fiqh',
          subtitle: 'Side-by-side comparison across all 4 schools',
        ),
      ],
      onSelected: (val) =>
          repo.updateProfile(profile.copyWith(perspectiveMode: val)),
    );
  }

  void _showConfidencePickerSheet(dynamic profile) {
    final repo = ref.read(assistantProfileRepositoryProvider);
    _showOptionPickerSheet<String>(
      title: 'Epistemic Humility Gate',
      currentValue: profile.confidenceMode as String,
      options: const [
        (
          value: 'when_low',
          label: 'When Evidence is Low',
          subtitle: 'State uncertainty if no canonical match is retrieved',
        ),
        (
          value: 'always',
          label: 'Always Explicit',
          subtitle: 'Display source verification confidence on every reply',
        ),
      ],
      onSelected: (val) =>
          repo.updateProfile(profile.copyWith(confidenceMode: val)),
    );
  }

  void _showVoiceSettingsSheet() {
    _showSheet(
      title: 'Voice Profile & Models',
      child: Consumer(
        builder: (ctx, ref, _) {
          final defaults = ref.watch(chatDefaultsProvider);
          final defaultsNotifier = ref.read(chatDefaultsProvider.notifier);
          final voicesAsync = ref.watch(voiceLibraryProvider);
          final voiceModelsAsync = ref.watch(voiceModelStatusProvider);
          final customVoices = voicesAsync.valueOrNull ?? [];

          final builtIn = [
            ('default_voice', 'AIDeen Natural (Default)'),
            ('af_bella', 'Bella (Clear Natural Tone)'),
            ('am_adam', 'Adam (Deep Natural Tone)'),
            ('af_sarah', 'Sarah (Gentle Tone)'),
            ('am_michael', 'Michael (Resonant Tone)'),
            for (final v in customVoices) (v.id, '${v.name} (Custom)'),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < builtIn.length; i++) ...[
                if (i > 0) _buildDivider(),
                InkWell(
                  onTap: () =>
                      defaultsNotifier.updateSelectedVoiceId(builtIn[i].$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          builtIn[i].$2,
                          style: TextStyle(
                            color: AppColors.textPrimaryOf(ctx),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (defaults.selectedVoiceId == builtIn[i].$1)
                          const Icon(
                            CupertinoIcons.checkmark_alt,
                            color: AppColors.emerald,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.surfaceLightOf(ctx),
                  foregroundColor: AppColors.textPrimaryOf(ctx),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  try {
                    await ref.read(chatVoiceServiceProvider).playProgressive(
                          text:
                              'As-salamu alaykum. This is your AIDeen Islamic assistant voice.',
                          voiceId: defaults.selectedVoiceId,
                        );
                  } catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text('Voice playback notice: $e')),
                      );
                    }
                  }
                },
                icon: const Icon(CupertinoIcons.speaker_2_fill, size: 16),
                label: const Text('Test Voice Playback'),
              ),
              const SizedBox(height: 20),
              Text(
                'VOICE MODELS',
                style: TextStyle(
                  color: AppColors.textMutedOf(ctx),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              voiceModelsAsync.when(
                data: (models) => Column(
                  children: models.map((model) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                model.displayName,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textPrimaryOf(ctx),
                                ),
                              ),
                              Text(
                                '${(model.totalSizeBytes / 1024 / 1024).toStringAsFixed(1)} MB',
                                style: AppTypography.monoSmall.copyWith(
                                  color: AppColors.textMutedOf(ctx),
                                ),
                              ),
                            ],
                          ),
                          if (model.status == VoiceModelStatus.ready)
                            const Text(
                              'Downloaded',
                              style: TextStyle(
                                color: AppColors.emerald,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else
                            TextButton(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: ctx,
                                  useRootNavigator: true,
                                  builder: (dCtx) => VoiceModelDownloadSheet(
                                    modelInfo: model,
                                    onDownloadRequested: () => ref
                                        .read(
                                          voiceModelDownloadProvider.notifier,
                                        )
                                        .startDownload(model.modelId),
                                    onCancelRequested: () {
                                      ref
                                          .read(
                                            voiceModelDownloadProvider.notifier,
                                          )
                                          .cancelDownload(model.modelId);
                                      Navigator.pop(dCtx);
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
                ),
                loading: () => const CupertinoActivityIndicator(),
                error: (err, _) => Text('Error: $err'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showChatDefaultsSheet() {
    _showSheet(
      title: 'Chat Context Defaults',
      child: Consumer(
        builder: (ctx, ref, _) {
          final defaults = ref.watch(chatDefaultsProvider);
          final notifier = ref.read(chatDefaultsProvider.notifier);
          final isDark = AppColors.isDark(ctx);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInlineSliderRow(
                title: 'Free Context Reserve',
                valueText: '${defaults.freeContext} tokens',
                value: defaults.freeContext.toDouble(),
                min: 128,
                max: 2048,
                divisions: 15,
                isDark: isDark,
                onChanged: (v) => notifier.updateFreeContext(v.round()),
              ),
              _buildDivider(),
              _buildInlineSliderRow(
                title: 'Keep Oldest Messages',
                valueText: '${defaults.keepOldestMessages} turns',
                value: defaults.keepOldestMessages.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                isDark: isDark,
                onChanged: (v) => notifier.updateKeepOldestMessages(v.round()),
              ),
              _buildDivider(),
              _buildInlineSliderRow(
                title: 'Knowledge Token Budget',
                valueText: '${defaults.loreBudget} tokens',
                value: defaults.loreBudget.toDouble(),
                min: 256,
                max: 4096,
                divisions: 15,
                isDark: isDark,
                onChanged: (v) => notifier.updateLoreBudget(v.round()),
              ),
              _buildDivider(),
              _buildInlineSliderRow(
                title: 'Memory Token Budget',
                valueText: '${defaults.memoryBudget} tokens',
                value: defaults.memoryBudget.toDouble(),
                min: 128,
                max: 2048,
                divisions: 15,
                isDark: isDark,
                onChanged: (v) => notifier.updateMemoryBudget(v.round()),
              ),
              _buildDivider(),
              _buildInlineSliderRow(
                title: 'Recent History Limit',
                valueText: '${defaults.recentHistoryLimit} turns',
                value: defaults.recentHistoryLimit.toDouble(),
                min: 5,
                max: 100,
                divisions: 19,
                isDark: isDark,
                onChanged: (v) => notifier.updateRecentHistoryLimit(v.round()),
              ),
              _buildDivider(),
              _buildInlineSliderRow(
                title: 'Entity TTL',
                valueText: '${defaults.entityTtl} turns',
                value: defaults.entityTtl.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                isDark: isDark,
                onChanged: (v) => notifier.updateEntityTtl(v.round()),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPrivacyModeSheet(PrivacySettings current) {
    final notifier = ref.read(privacySettingsProvider.notifier);
    _showSheet(
      title: 'Privacy & Network',
      child: Consumer(
        builder: (ctx, ref, _) {
          final mode =
              ref.watch(privacySettingsProvider).value?.mode ?? current.mode;
          final options = const [
            (
              PrivacyMode.privateOnly,
              'Strictly Offline (Private Only)',
              'Zero outbound requests; 100% local Quran & Hadith lookup.',
            ),
            (
              PrivacyMode.askBeforeWeb,
              'Ask Before Web Search',
              'Prompts you before querying trusted Islamic domains.',
            ),
            (
              PrivacyMode.webEnabled,
              'Web Enabled',
              'Allows DuckDuckGo keyless search on whitelisted Islamic portals.',
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < options.length; i++) ...[
                if (i > 0) _buildDivider(),
                InkWell(
                  onTap: () => notifier.updateMode(options[i].$1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                options[i].$2,
                                style: TextStyle(
                                  color: AppColors.textPrimaryOf(ctx),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                options[i].$3,
                                style: TextStyle(
                                  color: AppColors.textMutedOf(ctx),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (mode == options[i].$1)
                          const Icon(
                            CupertinoIcons.checkmark_alt,
                            color: AppColors.emerald,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (mode != PrivacyMode.privateOnly) ...[
                const SizedBox(height: 16),
                Text(
                  'TRUSTED DOMAIN WHITELIST',
                  style: TextStyle(
                    color: AppColors.textMutedOf(ctx),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: const [
                    'quran.com',
                    'sunnah.com',
                    'seekersguidance.org',
                    'islamqa.info',
                    'islamweb.net',
                    'dar-alifta.org',
                    'dorar.net',
                    'binbaz.org.sa',
                  ]
                      .map(
                        (d) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            d,
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _verifyKnowledgeBase() async {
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
            backgroundColor: AppColors.emerald,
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
  }

  String _resolveVoiceName(String voiceId, List<dynamic> customVoices) {
    switch (voiceId) {
      case 'default_voice':
        return 'AIDeen Natural';
      case 'af_bella':
        return 'Bella';
      case 'am_adam':
        return 'Adam';
      case 'af_sarah':
        return 'Sarah';
      case 'am_michael':
        return 'Michael';
      default:
        for (final v in customVoices) {
          if (v.id == voiceId) return v.name as String;
        }
        return 'Default';
    }
  }

  String _madhhabLabel(String val) {
    switch (val) {
      case 'hanafi':
        return 'Hanafi';
      case 'maliki':
        return 'Maliki';
      case 'shafii':
        return "Shafi'i";
      case 'hanbali':
        return 'Hanbali';
      default:
        return 'All 4 Schools';
    }
  }

  String _perspectiveLabel(String val) {
    switch (val) {
      case 'strict':
        return 'Single School';
      case 'compare':
        return 'Comparative';
      default:
        return 'Balanced';
    }
  }

  String _confidenceLabel(String val) {
    return val == 'always' ? 'Always Explicit' : 'When Low';
  }

  String _privacyLabel(PrivacyMode mode) {
    switch (mode) {
      case PrivacyMode.privateOnly:
        return 'Strictly Offline';
      case PrivacyMode.askBeforeWeb:
        return 'Ask Permission';
      case PrivacyMode.webEnabled:
        return 'Web Enabled';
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
