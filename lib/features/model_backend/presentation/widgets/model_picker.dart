import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/file_utils.dart';
import '../../domain/entities/model_info.dart';
import '../providers/model_providers.dart';

class ModelPicker extends ConsumerWidget {
  const ModelPicker({super.key});

  Future<void> _importModel(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);

      if (!context.mounted) return;
      if (result == null || result.files.single.path == null) return;

      final sourcePath = result.files.single.path!;
      debugPrint('Importing model from path: $sourcePath');

      var filename = p.basename(sourcePath);
      if (!filename.toLowerCase().endsWith('.gguf')) {
        debugPrint('File does not end with .gguf. Appending extension.');
        filename = '$filename.gguf';
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Expanded(
                child: Text(
                  'Copying model file into app storage... This may take a moment.',
                ),
              ),
            ],
          ),
        ),
      );

      final sourceFile = File(sourcePath);
      final modelsDir = await FileUtils.getModelsDirectory();
      final destinationPath = p.join(modelsDir.path, filename);

      await sourceFile.copy(destinationPath);

      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Model $filename imported successfully!')),
        );
      }

      ref.invalidate(availableModelsProvider);
    } catch (e) {
      if (context.mounted) {
        try {
          Navigator.of(context).pop();
        } catch (_) {}
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    }
  }

  Future<void> _deleteModel(
    BuildContext context,
    WidgetRef ref,
    ModelInfo model,
    bool isActive,
  ) async {
    if (isActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot delete the currently loaded model. Unload it first.',
          ),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Model?'),
        content: Text(
          'Are you sure you want to delete ${model.name}? This will permanently remove the file from your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final file = File(model.path);
        if (await file.exists()) {
          await file.delete();
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Model deleted successfully.')),
          );
        }
        ref.invalidate(availableModelsProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableModels = ref.watch(availableModelsProvider);
    final loadedModel = ref.watch(loadedModelProvider);
    final settings = ref.watch(modelSettingsProvider);
    final sampling = ref.watch(samplingParamsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your Local AI Models',
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.textPrimaryOf(context),
              ),
            ),
            TextButton.icon(
              onPressed: () => _importModel(context, ref),
              icon: const Icon(Icons.file_upload_outlined, size: 18),
              label: const Text('Import .gguf'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        availableModels.when(
          data: (models) {
            if (models.isEmpty) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.folder_open,
                    color: AppColors.textMutedOf(context),
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No GGUF models found in Documents/Models.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondaryOf(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Import a model file using the button above or copy files into the Models folder.',
                    style: AppTypography.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.borderOf(context)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int index = 0; index < models.length; index++) ...[
                        if (index > 0) const Divider(height: 1),
                        Builder(
                          builder: (context) {
                            final model = models[index];
                            final sizeGb =
                                (model.fileSize / (1024 * 1024 * 1024))
                                    .toStringAsFixed(1);
                            final isActive =
                                loadedModel.isLoaded &&
                                loadedModel.activeModel?.path == model.path;

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Text(
                                model.name,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontWeight: isActive
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isActive
                                      ? AppColors.primary
                                      : AppColors.textPrimaryOf(context),
                                ),
                              ),
                              subtitle: Text(
                                '${model.quantization} • ${sizeGb}GB',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isActive)
                                    const Chip(
                                      label: Text(
                                        'Active',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                      backgroundColor: AppColors.primary,
                                      visualDensity: VisualDensity.compact,
                                    )
                                  else
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: loadedModel.isLoading
                                          ? null
                                          : () async {
                                              try {
                                                await ref
                                                    .read(loadedModelProvider.notifier)
                                                    .load(
                                                      model.path,
                                                      settings: settings,
                                                      sampling: sampling,
                                                    );
                                              } catch (e) {
                                                if (context.mounted)
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Failed to load model: $e',
                                                      ),
                                                    ),
                                                  );
                                              }
                                            },
                                      child: const Text('Load'),
                                    ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.error,
                                    ),
                                    onPressed: () => _deleteModel(
                                      context,
                                      ref,
                                      model,
                                      isActive,
                                    ),
                                    tooltip: 'Delete Model',
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                if (loadedModel.activeModel != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Active Model Details',
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildBadge(
                        context,
                        'Format: ${loadedModel.activeModel!.quantization}',
                      ),
                      _buildBadge(
                        context,
                        'Context: ${loadedModel.activeModel!.contextSize}',
                      ),
                      if (loadedModel.activeModel!.parameterCount != null)
                        _buildBadge(
                          context,
                          'Params: ${loadedModel.activeModel!.parameterCount}',
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Text(
            'Error scanning folder: $err',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
        if (loadedModel.isLoading) ...[
          const SizedBox(height: 16),
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 8),
                Text('Loading weights to memory...'),
              ],
            ),
          ),
        ],
        if (loadedModel.error != null) ...[
          const SizedBox(height: 12),
          Text(
            loadedModel.error!,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ],
        if (loadedModel.isLoaded) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error),
              ),
              onPressed: loadedModel.isLoading
                  ? null
                  : () => ref.read(loadedModelProvider.notifier).unload(),
              icon: const Icon(Icons.power_settings_new),
              label: const Text('Unload Model'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBadge(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLightOf(context),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.borderOf(context), width: 0.5),
      ),
      child: Text(
        text,
        style: AppTypography.monoSmall.copyWith(color: AppColors.secondary),
      ),
    );
  }
}
