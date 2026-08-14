import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'core/utils/file_utils.dart';
import 'app.dart';

void main() async {
  // Ensure Flutter engine is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Documents directory structure
  await FileUtils.initializeDirectories();

  // Check for crash logs
  try {
    final dir = await getApplicationDocumentsDirectory();
    final logFile = File('${dir.path}/onnx_debug.log');
    
    if (logFile.existsSync()) {
      final logContent = await logFile.readAsString();
      if (logContent.isNotEmpty) {
        runApp(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              appBar: AppBar(title: const Text('Native Crash Log Detected'), backgroundColor: Colors.red),
              body: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(logContent, style: const TextStyle(fontFamily: 'monospace', fontSize: 10)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: logContent));
                          },
                          child: const Text('Copy Log'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            logFile.deleteSync();
                            runApp(const ProviderScope(child: App()));
                          },
                          child: const Text('Clear & Continue'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        return;
      }
    }
  } catch (e) {
    debugPrint("Failed to read crash log: $e");
  }

  // Run the Flutter app wrapped in ProviderScope for Riverpod
  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
