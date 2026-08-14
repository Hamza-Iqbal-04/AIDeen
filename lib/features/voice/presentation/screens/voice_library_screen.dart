import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/voice_profile.dart';
import '../providers/voice_providers.dart';

class VoiceLibraryScreen extends ConsumerWidget {
  const VoiceLibraryScreen({super.key});

  Future<void> _pickAndImportVoice(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );
    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      try {
        await ref.read(voiceRepositoryProvider).importVoice(filePath, overwrite: true);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Voice imported successfully!')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to import voice: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voicesAsync = ref.watch(voiceLibraryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Voice Library'),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.cloud_upload, color: AppColors.primary),
            tooltip: 'Import .ptvoice Package',
            onPressed: () => _pickAndImportVoice(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _pickAndImportVoice(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(CupertinoIcons.add, color: Colors.white),
        label: const Text('Import Voice (.ptvoice)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: voicesAsync.when(
        data: (voices) {
          if (voices.isEmpty) {
            return _buildEmptyState(context);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: voices.length,
            itemBuilder: (context, index) {
              return _VoiceCard(voice: voices[index]);
            },
          );
        },
        loading: () => const Center(child: CupertinoActivityIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(CupertinoIcons.waveform, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text('No Voices Found', style: AppTypography.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Create or import your first voice pack to use in chats.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _VoiceCard extends ConsumerWidget {
  final VoiceProfile voice;

  const _VoiceCard({required this.voice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            if (voice.previewAudioPath != null) ...[
              InkWell(
                onTap: () async {
                  final audioService = ref.read(audioPlaybackServiceProvider);
                  final appDir = await getApplicationDocumentsDirectory();
                  final absolutePath = p.join(appDir.path, voice.previewAudioPath);
                  final file = File(absolutePath);
                  if (await file.exists()) {
                    await audioService.playLocalFile(absolutePath);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Preview audio file missing')),
                      );
                    }
                  }
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(CupertinoIcons.play_arrow_solid, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 16),
            ],
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(voice.name, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    'Created: ${voice.createdAt.toLocal().toString().split(' ')[0]}',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            
            // Actions
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
              onSelected: (value) async {
                if (value == 'delete') {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Delete Voice'),
                      content: Text('Are you sure you want to delete ${voice.name}? This will remove all associated files permanently.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await ref.read(voiceRepositoryProvider).deleteVoice(voice.id);
                  }
                } else if (value == 'rename') {
                  // Stubbed for now
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Rename feature stubbed')),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'rename', child: Text('Rename')),
                const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
