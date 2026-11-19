import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/prompt_format.dart';
import '../providers/model_providers.dart';

class ModelSettingsPanel extends ConsumerWidget {
  const ModelSettingsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(modelSettingsProvider);
    final notifier = ref.read(modelSettingsProvider.notifier);
    final loadedModel = ref.watch(loadedModelProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Prompt Format Override
        if (loadedModel.activeModel != null) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Prompt Format', style: AppTypography.titleSmall),
            subtitle: Text(
              'Detected: ${loadedModel.activeModel!.detectedFormat.displayName}',
              style: AppTypography.bodySmall,
            ),
            trailing: DropdownButton<PromptFormat>(
              dropdownColor: AppColors.surfaceOf(context),
              value: loadedModel.activeModel!.promptFormatOverride,
              hint: Text('Auto', style: AppTypography.bodyMedium),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.primary),
              underline: const SizedBox(),
              items: [
                const DropdownMenuItem<PromptFormat>(
                  value: null,
                  child: Text('Auto'),
                ),
                ...PromptFormat.values.where((f) => f != PromptFormat.unknown).map((format) {
                  return DropdownMenuItem<PromptFormat>(
                    value: format,
                    child: Text(format.displayName),
                  );
                }),
              ],
              onChanged: loadedModel.isLoading
                  ? null
                  : (val) async {
                      final repo = ref.read(modelRepositoryProvider);
                      final updatedModel = loadedModel.activeModel!.copyWith(promptFormatOverride: val);
                      await repo.updateModelConfig(updatedModel);
                      // Trigger UI reload
                      ref.invalidate(loadedModelProvider);
                    },
            ),
          ),
          Divider(color: AppColors.borderOf(context)),
          const SizedBox(height: 8),

          if (loadedModel.activeModel!.promptFormatOverride == PromptFormat.custom) ...[
            _CustomTemplateEditor(
              model: loadedModel.activeModel!,
              onSave: (template) async {
                final repo = ref.read(modelRepositoryProvider);
                final updatedModel = loadedModel.activeModel!.copyWith(customPromptTemplate: template);
                await repo.updateModelConfig(updatedModel);
                ref.invalidate(loadedModelProvider);
              },
            ),
            Divider(color: AppColors.borderOf(context)),
            const SizedBox(height: 8),
          ],
        ],

        // Context Size
        _buildSliderSetting(
          title: 'Context Limit (tokens)',
          value: settings.contextSize.toDouble(),
          min: 512.0,
          max: 16384.0,
          divisions: 31,
          label: '${settings.contextSize} tokens',
          onChanged: loadedModel.isLoading
              ? null
              : (val) {
                  notifier.state = settings.copyWith(contextSize: val.round());
                },
        ),

        // Threads
        _buildSliderSetting(
          title: 'Inference Threads',
          value: settings.threads.toDouble(),
          min: 1.0,
          max: 16.0,
          divisions: 15,
          label: '${settings.threads} threads',
          onChanged: loadedModel.isLoading
              ? null
              : (val) {
                  notifier.state = settings.copyWith(threads: val.round());
                },
        ),

        // GPU Layers
        _buildSliderSetting(
          title: 'GPU Layers Offload (Apple Metal / Vulkan)',
          value: settings.gpuLayers.toDouble(),
          min: 0.0,
          max: 99.0,
          divisions: 99,
          label: settings.gpuLayers == 99 ? 'Full Offload (99)' : '${settings.gpuLayers} layers',
          onChanged: loadedModel.isLoading
              ? null
              : (val) {
                  notifier.state = settings.copyWith(gpuLayers: val.round());
                },
        ),

        // Batch Size
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Batch Size', style: AppTypography.titleSmall),
          subtitle: Text(
            'Size of prompt chunks processed in parallel.',
            style: AppTypography.bodySmall,
          ),
          trailing: DropdownButton<int>(
            dropdownColor: AppColors.surfaceOf(context),
            value: settings.batchSize,
            underline: const SizedBox(),
            style: AppTypography.bodyMedium.copyWith(color: AppColors.primary),
            items: [128, 256, 512, 1024].map((size) {
              return DropdownMenuItem<int>(
                value: size,
                child: Text('$size'),
              );
            }).toList(),
            onChanged: loadedModel.isLoading
                ? null
                : (val) {
                    if (val != null) {
                      notifier.state = settings.copyWith(batchSize: val);
                    }
                  },
          ),
        ),
      ],
    );
  }

  Widget _buildSliderSetting({
    required String title,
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
            Expanded(
              child: Text(title, style: AppTypography.titleSmall, overflow: TextOverflow.ellipsis),
            ),
            Text(
              label,
              style: AppTypography.monoSmall.copyWith(color: AppColors.secondary),
            ),
          ],
        ),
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
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CustomTemplateEditor extends StatefulWidget {
  final dynamic model; // ModelInfo but avoiding circular import
  final Function(String) onSave;

  const _CustomTemplateEditor({required this.model, required this.onSave});

  @override
  State<_CustomTemplateEditor> createState() => _CustomTemplateEditorState();
}

class _CustomTemplateEditorState extends State<_CustomTemplateEditor> {
  late TextEditingController _controller;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.model.customPromptTemplate ?? widget.model.chatTemplateString ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _CustomTemplateEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing && oldWidget.model.customPromptTemplate != widget.model.customPromptTemplate) {
      _controller.text = widget.model.customPromptTemplate ?? widget.model.chatTemplateString ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text('Custom Jinja Template', style: AppTypography.titleSmall, overflow: TextOverflow.ellipsis)),
            TextButton.icon(
              icon: const Icon(Icons.save, size: 16),
              label: const Text('Save'),
              onPressed: () {
                setState(() => _isEditing = false);
                widget.onSave(_controller.text);
              },
            )
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          maxLines: 8,
          minLines: 3,
          style: AppTypography.monoSmall.copyWith(color: AppColors.textPrimaryOf(context), fontSize: 12),
          decoration: InputDecoration(
            hintText: 'Enter Jinja2 template here...',
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.surfaceLightOf(context),
          ),
          onChanged: (_) {
            if (!_isEditing) setState(() => _isEditing = true);
          },
        ),
        if (_isEditing)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text('Unsaved changes', style: AppTypography.labelSmall.copyWith(color: AppColors.error)),
          ),
      ],
    );
  }
}
