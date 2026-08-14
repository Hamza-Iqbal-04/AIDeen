import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class PocketTtsCoreml {
  static const MethodChannel _channel = MethodChannel('pocket_tts_coreml');

  static void setNativeLogHandler(void Function(String message) handler) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'nativeLog') {
        handler(call.arguments as String);
      }
    });
  }

  static Future<Map<String, String>> initialize() async {
    debugPrint('[PocketTTS Dart] Calling initialize()');
    final result = await _channel.invokeMapMethod<String, String>('initialize');
    debugPrint('[PocketTTS Dart] Returned from initialize()');
    return result ?? {};
  }

  static Future<List<String>> getAvailableVoices() async {
    debugPrint('[PocketTTS Dart] Calling getAvailableVoices()');
    final result = await _channel.invokeListMethod<String>('getAvailableVoices');
    debugPrint('[PocketTTS Dart] Returned from getAvailableVoices()');
    return result ?? [];
  }

  static Future<Map<String, dynamic>> validateVoice(String voice) async {
    debugPrint('[PocketTTS Dart] Calling validateVoice($voice)');
    final result = await _channel.invokeMapMethod<String, dynamic>('validateVoice', {'voice': voice});
    debugPrint('[PocketTTS Dart] Returned from validateVoice()');
    return result ?? {};
  }

  static Future<Map<String, dynamic>?> synthesize({required String text, String? voice}) async {
    debugPrint('[PocketTTS Dart] Calling synthesize(voice: $voice)');
    final result = await _channel.invokeMapMethod<String, dynamic>('synthesize', {
      'text': text,
      'voice': voice,
    });
    debugPrint('[PocketTTS Dart] Returned from synthesize()');
    return result;
  }

  static Future<bool> deleteVoice(String voice) async {
    debugPrint('[PocketTTS Dart] Calling deleteVoice($voice)');
    final result = await _channel.invokeMethod<bool>('deleteVoice', {'voice': voice});
    debugPrint('[PocketTTS Dart] Returned from deleteVoice()');
    return result ?? false;
  }

  static Future<String?> getConstantsBinDirectory() async {
    debugPrint('[PocketTTS Dart] Calling getConstantsBinDirectory()');
    final result = await _channel.invokeMethod<String>('getConstantsBinDirectory');
    debugPrint('[PocketTTS Dart] Returned from getConstantsBinDirectory()');
    return result;
  }
}

