import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/voice_profile.dart';
import '../providers/voice_providers.dart';

class VoiceLibraryScreen extends ConsumerWidget {
  const VoiceLibraryScreen({super.key});

  Future<void> _pickAndImportVoice(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      try {
        await ref
            .read(voiceRepositoryProvider)
            .importVoice(filePath, overwrite: true);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Voice imported successfully!')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to import voice: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voicesAsync = ref.watch(voiceLibraryProvider);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            isApple ? CupertinoIcons.chevron_back : Icons.arrow_back,
            color: AppColors.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Voice Library',
          style: TextStyle(
            color: AppColors.textPrimaryOf(context),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.backgroundOf(context),
        elevation: 0,
        shape: Border(
          bottom: BorderSide(color: AppColors.borderOf(context), width: 0.5),
        ),
      ),
      body: ResponsiveContainer(
        maxWidth: 640,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'On-Device PocketTTS Voices (.ptvoice)',
                style: TextStyle(
                  color: AppColors.textMutedOf(context),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: voicesAsync.when(
                  data: (voices) {
                    if (voices.isEmpty) {
                      return _buildEmptyState(context);
                    }
                    return SingleChildScrollView(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.borderOf(context),
                            width: 0.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (int i = 0; i < voices.length; i++) ...[
                              if (i > 0)
                                Divider(
                                  height: 0.5,
                                  thickness: 0.5,
                                  color: AppColors.borderOf(context),
                                ),
                              _VoiceRow(voice: voices[i]),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CupertinoActivityIndicator()),
                  error: (error, _) => Center(
                    child: Text(
                      'Error: $error',
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SafeArea(
                top: false,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => _pickAndImportVoice(context, ref),
                  child: const Text(
                    '+ Import .ptvoice Package',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.waveform,
            size: 54,
            color: AppColors.textMutedOf(context),
          ),
          const SizedBox(height: 14),
          Text(
            'No Custom Voices Imported',
            style: TextStyle(
              color: AppColors.textPrimaryOf(context),
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Import a .ptvoice package below to add custom voices.',
            style: TextStyle(
              color: AppColors.textMutedOf(context),
              fontSize: 13.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _VoiceRow extends ConsumerWidget {
  final VoiceProfile voice;

  const _VoiceRow({required this.voice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (voice.previewAudioPath != null) ...[
            GestureDetector(
              onTap: () async {
                final audioService = ref.read(audioPlaybackServiceProvider);
                final appDir = await getApplicationDocumentsDirectory();
                final absolutePath =
                    p.join(appDir.path, voice.previewAudioPath);
                final file = File(absolutePath);
                if (await file.exists()) {
                  await audioService.playLocalFile(absolutePath);
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Preview audio file missing'),
                    ),
                  );
                }
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLightOf(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.play_fill,
                  size: 15,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voice.name,
                  style: TextStyle(
                    color: AppColors.textPrimaryOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Imported ${voice.createdAt.toLocal().toString().split(' ')[0]}',
                  style: TextStyle(
                    color: AppColors.textMutedOf(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              CupertinoIcons.trash,
              size: 18,
              color: AppColors.error,
            ),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  backgroundColor: AppColors.surfaceOf(c),
                  title: Text(
                    'Delete Voice',
                    style: TextStyle(color: AppColors.textPrimaryOf(c)),
                  ),
                  content: Text(
                    'Delete ${voice.name}? Associated voice files will be removed.',
                    style: TextStyle(color: AppColors.textSecondaryOf(c)),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(voiceRepositoryProvider).deleteVoice(voice.id);
              }
            },
          ),
        ],
      ),
    );
  }
}
