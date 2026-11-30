import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/sampling_presets.dart';
import '../providers/model_providers.dart';
import '../../domain/entities/sampling_params.dart';

class SamplingSettingsPanel extends ConsumerWidget {
  const SamplingSettingsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sampling = ref.watch(samplingParamsProvider);
    final notifier = ref.read(samplingParamsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Presets Segmented Selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Quick Presets', style: AppTypography.titleSmall),
            Text(
              sampling.presetName,
              style: AppTypography.monoSmall.copyWith(color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlidingSegmentedControl<String>(
            groupValue: sampling.presetName,
            backgroundColor: AppColors.surfaceLightOf(context),
            thumbColor: AppColors.surfaceOf(context),
            children: {
              for (final name in SamplingPresets.presetNames)
                name: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: sampling.presetName == name ? AppColors.textPrimaryOf(context) : AppColors.textSecondaryOf(context),
                      fontWeight: sampling.presetName == name ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
            },
            onValueChanged: (name) {
              if (name != null) {
                final rawPreset = SamplingPresets.getPresetByName(name);
                notifier.state = SamplingParams(
                  maxTokens: sampling.maxTokens,
                  temperature: (rawPreset['temperature'] ?? 0.8).toDouble(),
                  topP: (rawPreset['topP'] ?? 0.95).toDouble(),
                  topK: rawPreset['topK'] ?? 40,
                  minP: (rawPreset['minP'] ?? 0.05).toDouble(),
                  repeatPenalty: (rawPreset['repeat_penalty'] ?? 1.1).toDouble(),
                  repeatLastN: rawPreset['repeat_last_n'] ?? 64,
                  mirostat: rawPreset['mirostat'] ?? 0,
                  mirostatTau: (rawPreset['mirostat_tau'] ?? 5.0).toDouble(),
                  mirostatEta: (rawPreset['mirostat_eta'] ?? 0.1).toDouble(),
                  seed: sampling.seed,
                  presetName: name,
                );
              }
            },
          ),
        ),
        const SizedBox(height: 20),

        // Max Output Tokens
        _buildSamplerSlider(
          title: 'Max Output Tokens',
          description: 'Maximum tokens to generate per consultation response.',
          value: sampling.maxTokens.toDouble(),
          min: 128.0,
          max: 400.0,
          divisions: 272,
          label: '${sampling.maxTokens}',
          onChanged: (val) {
            notifier.state = sampling.copyWith(
              maxTokens: val.round(),
              presetName: 'Custom',
            );
          },
        ),

        // Temperature Slider
        _buildSamplerSlider(
          title: 'Temperature',
          description: 'Higher values increase randomness, lower values are more repetitive.',
          value: sampling.temperature,
          min: 0.0,
          max: 2.0,
          divisions: 4,
          label: sampling.temperature.toStringAsFixed(2),
          onChanged: (val) {
            notifier.state = sampling.copyWith(
              temperature: val,
              presetName: 'Custom',
            );
          },
        ),

        // Top P
        _buildSamplerSlider(
          title: 'Top P (Nucleus)',
          description: 'Selects tokens from the cumulative probability sets.',
          value: sampling.topP,
          min: 0.0,
          max: 1.0,
          divisions: 20,
          label: sampling.topP.toStringAsFixed(2),
          onChanged: (val) {
            notifier.state = sampling.copyWith(
              topP: val,
              presetName: 'Custom',
            );
          },
        ),

        // Min P
        _buildSamplerSlider(
          title: 'Min P',
          description: 'Discards tokens with probability less than Min P.',
          value: sampling.minP,
          min: 0.0,
          max: 1.0,
          divisions: 20,
          label: sampling.minP.toStringAsFixed(2),
          onChanged: (val) {
            notifier.state = sampling.copyWith(
              minP: val,
              presetName: 'Custom',
            );
          },
        ),

        // Repeat Penalty
        _buildSamplerSlider(
          title: 'Repetition Penalty',
          description: 'Controls the penalty applied to previously generated text.',
          value: sampling.repeatPenalty,
          min: 1.0,
          max: 2.0,
          divisions: 20,
          label: sampling.repeatPenalty.toStringAsFixed(2),
          onChanged: (val) {
            notifier.state = sampling.copyWith(
              repeatPenalty: val,
              presetName: 'Custom',
            );
          },
        ),

        // Top K
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Top K', style: AppTypography.titleSmall),
          subtitle: Text(
            'Only select from the K highest-probability tokens.',
            style: AppTypography.bodySmall,
          ),
          trailing: DropdownButton<int>(
            dropdownColor: AppColors.surfaceOf(context),
            value: sampling.topK,
            underline: const SizedBox(),
            style: AppTypography.monoSmall.copyWith(color: AppColors.primary, fontSize: 14),
            items: [10, 20, 30, 40, 50, 80, 100].map((size) {
              return DropdownMenuItem<int>(
                value: size,
                child: Text('$size'),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                notifier.state = sampling.copyWith(
                  topK: val,
                  presetName: 'Custom',
                );
              }
            },
          ),
        ),
        
        // Seed
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Generation Seed', style: AppTypography.titleSmall),
                  const SizedBox(height: 2),
                  Text('Set to -1 for random generation.', style: AppTypography.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 16),
            _SeedEditor(
              seed: sampling.seed,
              onChanged: (newSeed) {
                notifier.state = sampling.copyWith(seed: newSeed, presetName: 'Custom');
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSamplerSlider({
    required String title,
    required String description,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String label,
    required void Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTypography.titleSmall),
            Text(
              label,
              style: AppTypography.monoSmall.copyWith(color: AppColors.secondary),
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
        const SizedBox(height: 16),
      ],
    );
  }
}

class _SeedEditor extends StatefulWidget {
  final int seed;
  final Function(int) onChanged;

  const _SeedEditor({required this.seed, required this.onChanged});

  @override
  State<_SeedEditor> createState() => _SeedEditorState();
}

class _SeedEditorState extends State<_SeedEditor> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.seed.toString());
  }

  @override
  void didUpdateWidget(covariant _SeedEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed && _controller.text != widget.seed.toString()) {
      _controller.text = widget.seed.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: CupertinoTextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        style: AppTypography.monoSmall.copyWith(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onSubmitted: (val) {
          final seed = int.tryParse(val);
          if (seed != null) {
            widget.onChanged(seed);
          } else {
            _controller.text = widget.seed.toString();
          }
        },
        suffix: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.arrow_2_circlepath, size: 16),
          onPressed: () {
            _controller.text = '-1';
            widget.onChanged(-1);
          },
        ),
      ),
    );
  }
}
