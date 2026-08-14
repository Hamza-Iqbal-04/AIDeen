import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/voice_model_download_provider.dart';
import '../../domain/entities/voice_model_info.dart';
import '../../infrastructure/model_downloader/model_downloader.dart';

class VoiceModelDownloadSheet extends ConsumerWidget {
  final VoiceModelInfo modelInfo;
  final VoidCallback onDownloadRequested;
  final VoidCallback onCancelRequested;

  const VoiceModelDownloadSheet({
    super.key,
    required this.modelInfo,
    required this.onDownloadRequested,
    required this.onCancelRequested,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloads = ref.watch(voiceModelDownloadProvider);
    final progress = downloads[modelInfo.modelId];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Download ${modelInfo.displayName}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Size: ${(modelInfo.totalSizeBytes / 1024 / 1024).toStringAsFixed(1)} MB',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (progress == null) ...[
            ElevatedButton(
              onPressed: onDownloadRequested,
              child: const Text('Download'),
            ),
          ] else ...[
            if (progress.phase == DownloadPhase.downloading) ...[
              LinearProgressIndicator(
                value: progress.totalBytes > 0
                    ? progress.bytesDownloaded / progress.totalBytes
                    : null,
              ),
              const SizedBox(height: 8),
              Text(
                'Downloading: ${(progress.bytesDownloaded / 1024 / 1024).toStringAsFixed(1)} MB / ${(progress.totalBytes / 1024 / 1024).toStringAsFixed(1)} MB',
                textAlign: TextAlign.center,
              ),
            ] else if (progress.phase == DownloadPhase.verifying) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Verifying file...', textAlign: TextAlign.center),
            ] else if (progress.phase == DownloadPhase.extracting) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Extracting archive...', textAlign: TextAlign.center),
            ] else if (progress.phase == DownloadPhase.validatingFiles) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text('Validating files...', textAlign: TextAlign.center),
            ] else if (progress.phase == DownloadPhase.error) ...[
              Text(
                'Error: ${progress.errorMessage}',
                style: const TextStyle(color: Colors.red),
              ),
            ] else if (progress.phase == DownloadPhase.done) ...[
              const Icon(Icons.check_circle, color: Colors.green, size: 48),
              const SizedBox(height: 8),
              const Text('Download complete!', textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            if (progress.phase != DownloadPhase.done)
              OutlinedButton(
                onPressed: onCancelRequested,
                child: const Text('Cancel'),
              ),
          ],
        ],
      ),
    );
  }
}
