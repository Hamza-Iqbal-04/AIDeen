import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/pipeline_diagnostics_logger.dart';

class PipelineDiagnosticsScreen extends ConsumerWidget {
  const PipelineDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logger = ref.watch(pipelineDiagnosticsLoggerProvider);
    final logs = logger.logs;
    final providerLogs = logger.providerLogs;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pipeline Diagnostics'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Characters'),
              Tab(text: 'Provider'),
              Tab(text: 'Lifecycle'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () {
                final charText = logs.map((l) => '${l.formattedTime} - ${l.characterName} [${l.detectionSource}]: UI=${l.uiState}, DB=${l.dbSearchStatus}, Fandom=${l.fandomRequestUrl}, FileEx=${l.fileExists}').join('\n');
                final provText = providerLogs.map((l) {
                  if (l.isCacheHit) {
                    return '${l.formattedTime} - MSG: ${l.messageId}\n  CACHE HIT: ${l.detectedEntities.isEmpty ? "(empty)" : l.detectedEntities.join(", ")}\n  Cached while streaming: ${l.cachedWhileStreaming}\n  Message length when cached: ${l.messageLengthWhenCached}\n  Generation complete: ${l.generationComplete}';
                  } else {
                    return '${l.formattedTime} - MSG: ${l.messageId}\n  New: ${l.isNewMessage}, FastPath: ${l.usedCacheFastPath}\n  Phase: ${l.detectionPhase}, ProcessCalled: ${l.processCalled}\n  Yielded: ${l.yieldedToUi}, Entities: ${l.detectedEntities.join(', ')}\n  EmptyReason: ${l.emptyYieldReason ?? 'N/A'}';
                  }
                }).join('\n\n');
                final lifeText = ref.read(pipelineDiagnosticsLoggerProvider).lifecycleLogs.map((l) => '${l.formattedTime} - [${l.providerHash}] MSG: ${l.messageId} - ${l.event}').join('\n');
                final text = '--- CHARACTER LOGS ---\n$charText\n\n--- PROVIDER LOGS ---\n$provText\n\n--- LIFECYCLE LOGS ---\n$lifeText';
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logs copied to clipboard')));
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                ref.read(pipelineDiagnosticsLoggerProvider).clear();
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _buildCharacterLogs(logs),
            _buildProviderLogs(providerLogs),
            _buildLifecycleLogs(logger.lifecycleLogs),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterLogs(List<PipelineLogEntry> logs) {
    return ListView.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${log.characterName} (${log.detectionSource})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      log.formattedTime,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _buildRow('Universe', log.universe ?? 'null'),
                _buildRow('Fandom URL', log.fandomRequestUrl ?? 'null'),
                _buildRow('HTTP Status', log.httpStatus?.toString() ?? 'null'),
                _buildRow('Image Returned', log.imageUrlReturned ?? 'null'),
                _buildRow('File Written', log.filePathWritten ?? 'null'),
                _buildRow('File Exists', log.fileExists ? 'YES' : 'NO', color: log.fileExists ? Colors.green : Colors.red),
                _buildRow('DB Path', log.dbLocalImagePath ?? 'null'),
                _buildRow('DB Status', log.dbSearchStatus ?? 'null'),
                _buildRow('UI State', log.uiState, color: log.uiState == 'Portrait' ? Colors.green : Colors.orange),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProviderLogs(List<ProviderInvocationLogEntry> logs) {
    return ListView.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Msg: ${log.messageId}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      log.formattedTime,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (log.isCacheHit) ...[
                  const Divider(),
                  const Text('CACHE HIT', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  _buildRow('Cached Entities', log.detectedEntities.isEmpty ? '(empty)' : log.detectedEntities.join(', ')),
                  if (log.detectedEntities.isEmpty) const Text('Why was this cached?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  _buildRow('Cached while streaming', log.cachedWhileStreaming == true ? 'true' : 'false'),
                  _buildRow('Message length when cached', log.messageLengthWhenCached?.toString() ?? 'unknown'),
                  _buildRow('Generation complete', log.generationComplete == true ? 'true' : 'false'),
                  const Divider(),
                ] else ...[
                  _buildRow('Is New Message', log.isNewMessage ? 'YES' : 'NO'),
                  _buildRow('Cache Fast-Path', log.usedCacheFastPath ? 'YES' : 'NO'),
                  _buildRow('Detection Phase', log.detectionPhase ?? 'N/A'),
                  _buildRow('Process Called', log.processCalled ? 'YES' : 'NO'),
                  _buildRow('Yielded to UI', log.yieldedToUi ? 'YES' : 'NO'),
                  _buildRow('Detected Entities', log.detectedEntities.isEmpty ? 'None' : log.detectedEntities.join(', ')),
                  if (log.emptyYieldReason != null)
                    _buildRow('Empty Reason', log.emptyYieldReason!, color: Colors.orange),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLifecycleLogs(List<ProviderLifecycleLogEntry> logs) {
    return ListView.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hash: ${log.providerHash}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    Text(
                      log.formattedTime,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('MSG: ${log.messageId}', style: const TextStyle(fontSize: 12)),
                Text('Event: ${log.event}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: log.event == 'Created' ? Colors.green : (log.event == 'Disposed' ? Colors.red : Colors.blue))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
