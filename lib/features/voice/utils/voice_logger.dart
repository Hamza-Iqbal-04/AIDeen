import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class VoiceLogger {
  static void Function(String message)? onLog;

  static final _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
  );

  static void logEvent(String message) {
    onLog?.call(message);
    if (kDebugMode) {
      _logger.i('🎙️ [Voice Event] $message');
    }
  }

  static void logTiming(String operation, Duration duration) {
    final msg = '$operation took ${duration.inMilliseconds} ms';
    onLog?.call(msg);
    if (kDebugMode) {
      _logger.d('⏱️ [Voice Timing] $msg');
    }
  }

  static void logError(String message, [dynamic error, StackTrace? stackTrace]) {
    final msg = '$message${error != null ? ": $error" : ""}';
    onLog?.call('ERROR: $msg');
    if (kDebugMode) {
      _logger.e('❌ [Voice Error] $message', error: error, stackTrace: stackTrace);
    }
  }
}

