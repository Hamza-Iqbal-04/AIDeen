import 'dart:async';

class Mutex {
  Future<void>? _lastOperation;

  /// Acquires the lock and runs the [action].
  /// Guarantees strict serialization of asynchronous tasks.
  Future<T> protect<T>(Future<T> Function() action) async {
    final previous = _lastOperation;
    final completer = Completer<void>();
    _lastOperation = completer.future;

    if (previous != null) {
      try {
        await previous;
      } catch (_) {
        // Ignore errors from previous operations
      }
    }

    try {
      return await action();
    } finally {
      completer.complete();
    }
  }
}
