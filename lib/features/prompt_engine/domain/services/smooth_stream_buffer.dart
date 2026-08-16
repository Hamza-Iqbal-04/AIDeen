import 'dart:async';

class SmoothStreamBuffer {
  final Duration flushInterval;
  final StringBuffer _buffer = StringBuffer();
  Timer? _timer;
  StreamController<String>? _controller;

  SmoothStreamBuffer({
    this.flushInterval = const Duration(milliseconds: 20), // 50fps UI frame pacing
  });

  /// Wraps a raw token stream into a smooth UI-pacing stream
  Stream<String> transform(Stream<String> rawTokenStream) {
    _controller = StreamController<String>(
      onCancel: () {
        _timer?.cancel();
        _timer = null;
      },
    );

    rawTokenStream.listen(
      (token) {
        _buffer.write(token);

        // Immediate flush on sentence/paragraph breaks
        if (token.contains('\n') || token.contains('।') || token.contains('؟') || token.contains('۔')) {
          _flush();
          return;
        }

        // Start pacing timer if not already active
        _timer ??= Timer(flushInterval, _flush);
      },
      onError: (error, stack) {
        _flush();
        _controller?.addError(error, stack);
      },
      onDone: () {
        _flush();
        _controller?.close();
      },
    );

    return _controller!.stream;
  }

  void _flush() {
    _timer?.cancel();
    _timer = null;

    if (_buffer.isNotEmpty && _controller != null && !_controller!.isClosed) {
      final chunk = _buffer.toString();
      _buffer.clear();
      _controller!.add(chunk);
    }
  }
}
