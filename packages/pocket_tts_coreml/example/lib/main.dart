import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io';
import 'package:pocket_tts_coreml/pocket_tts_coreml.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _status = 'Not initialized';
  List<String> _voices = [];
  Map<String, String> _paths = {};

  Future<void> _init() async {
    setState(() => _status = 'Initializing (Downloading Models)...');
    try {
      final paths = await PocketTtsCoreml.initialize();
      final voices = await PocketTtsCoreml.getAvailableVoices();
      setState(() {
        _paths = paths;
        _voices = voices;
        _status = 'Initialized successfully';
      });
    } catch (e) {
      setState(() => _status = 'Error: $e');
    }
  }

  Future<void> _synthesizeAlba() async {
    setState(() => _status = 'Synthesizing with alba...');
    try {
      final audioData = await PocketTtsCoreml.synthesize(text: "Hello there, I am the official Alba voice.", voice: "alba");
      if (audioData != null) {
        setState(() => _status = 'Synthesized ${audioData.length} bytes of WAV data!');
      } else {
        setState(() => _status = 'Synthesis returned null');
      }
    } catch (e) {
      setState(() => _status = 'Error: $e');
    }
  }

  Future<void> _injectAndSynthesizeDany() async {
    if (_paths.isEmpty || _paths['constantsBinDirectory'] == null) {
      setState(() => _status = 'Error: Initialize first to resolve constantsBinDirectory.');
      return;
    }
    
    setState(() => _status = 'Injecting dany_custom.safetensors...');
    try {
      // 1. Copy from assets to constantsBinDirectory
      final byteData = await rootBundle.load('assets/dany_custom.safetensors');
      final targetPath = '${_paths['constantsBinDirectory']}/dany_custom.safetensors';
      final file = File(targetPath);
      await file.writeAsBytes(byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));
      
      // 2. Refresh Available Voices
      final voices = await PocketTtsCoreml.getAvailableVoices();
      setState(() {
        _voices = voices;
        _status = 'Voice injected. Available voices updated.';
      });
      
      // 3. Synthesize
      if (!voices.contains('dany_custom')) {
        setState(() => _status = 'Error: dany_custom not found after injection!');
        return;
      }
      
      setState(() => _status = 'Synthesizing with dany_custom...');
      final audioData = await PocketTtsCoreml.synthesize(text: "Hello there, I am your custom voice, Dany.", voice: "dany_custom");
      if (audioData != null) {
        setState(() => _status = 'Synthesized ${audioData.length} bytes using Dany!');
      } else {
        setState(() => _status = 'Synthesis returned null');
      }
    } catch (e) {
      setState(() => _status = 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('PocketTTS CoreML Phase 1')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Status: $_status', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text('Base Dir: ${_paths['baseDirectory'] ?? 'Unknown'}', style: const TextStyle(fontSize: 10)),
              Text('Constants Bin Dir: ${_paths['constantsBinDirectory'] ?? 'Unknown'}', style: const TextStyle(fontSize: 10)),
              const SizedBox(height: 16),
              Text('Voices: ${_voices.join(', ')}'),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _init,
                child: const Text('1. Initialize Models'),
              ),
              ElevatedButton(
                onPressed: _synthesizeAlba,
                child: const Text('2. Synthesize (Alba)'),
              ),
              ElevatedButton(
                onPressed: _injectAndSynthesizeDany,
                child: const Text('3. Inject & Synthesize (Dany)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
