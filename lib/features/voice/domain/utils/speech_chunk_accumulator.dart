import 'dart:async';

class SpeechChunkAccumulator {
  final void Function(String chunk) onChunkEmitted;
  final void Function()? onForceSplitMetrics;
  final void Function()? onTimeoutFlushMetrics;
  final void Function()? onMergeMetrics;
  
  final int minChunkLength;
  final int preferredChunkLength;
  final int maxChunkLength;
  final int commaSplitThreshold;
  final Duration flushTimeout;
  final Duration graceWindow;
  final bool skipRoleplayNarration;

  String _buffer = '';
  Timer? _flushTimer;
  Timer? _graceTimer;
  bool _isFinished = false;
  
  // Markdown state
  bool _insideCodeBlock = false;
  bool _insideQuotes = false;
  bool _insideNarration = false;

  SpeechChunkAccumulator({
    required this.onChunkEmitted,
    this.onForceSplitMetrics,
    this.onTimeoutFlushMetrics,
    this.onMergeMetrics,
    this.minChunkLength = 40,
    this.preferredChunkLength = 100,
    this.maxChunkLength = 220,
    this.commaSplitThreshold = 100,
    this.flushTimeout = const Duration(milliseconds: 1500),
    this.graceWindow = const Duration(milliseconds: 300),
    this.skipRoleplayNarration = false,
  });

  void addText(String text) {
    if (_isFinished) return;

    // Filter roleplay narration if enabled
    String processedText;
    if (skipRoleplayNarration) {
      final buffer = StringBuffer();
      for (int i = 0; i < text.length; i++) {
        if (text[i] == '*') {
          _insideNarration = !_insideNarration;
          continue;
        }
        if (!_insideNarration) {
          buffer.write(text[i]);
        }
      }
      processedText = buffer.toString();
    } else {
      processedText = text;
    }
    
    // Process markdown code blocks before adding to TTS buffer
    // We do this by splitting the incoming text by triple backticks
    final parts = processedText.split('```');
    if (parts.length > 1) {
      for (int i = 0; i < parts.length; i++) {
        if (i > 0) {
          _insideCodeBlock = !_insideCodeBlock;
        }
        if (!_insideCodeBlock) {
          _buffer += parts[i];
        }
      }
    } else {
      if (!_insideCodeBlock) {
        _buffer += processedText;
      }
    }

    _checkBuffer();
    _resetFlushTimer();
  }

  void complete() {
    _isFinished = true;
    _flushTimer?.cancel();
    _graceTimer?.cancel();
    _emitBuffer(force: true);
  }
  
  void cancel() {
    _isFinished = true;
    _flushTimer?.cancel();
    _graceTimer?.cancel();
    _buffer = '';
    _insideQuotes = false;
    _insideNarration = false;
  }

  void _resetFlushTimer() {
    _flushTimer?.cancel();
    _flushTimer = Timer(flushTimeout, () {
      if (_buffer.trim().length >= minChunkLength) {
        _emitNearestSafeBoundary();
      }
    });
  }

  void _checkBuffer() {
    if (_buffer.trim().isEmpty) return;
    
    // If we exceed absolute maximum length, force split
    if (_buffer.length >= maxChunkLength) {
      _forceSplit();
      return;
    }

    // Look for natural boundaries
    final splitIndex = _findSplitIndex();
    if (splitIndex != -1) {
      final chunkCandidate = _buffer.substring(0, splitIndex).trim();
      
      // Too small? Keep waiting unless it's the absolute end
      if (chunkCandidate.length < minChunkLength) {
        return;
      }

      // We have a valid chunk. 
      // Start grace window to see if we can merge the next sentence.
      if (_graceTimer == null || !_graceTimer!.isActive) {
        _graceTimer = Timer(graceWindow, () {
          // Grace window expired. See if buffer is still valid to emit.
          final finalSplit = _findSplitIndex();
          if (finalSplit != -1) {
             _emitExtracted(finalSplit);
          }
        });
      }
    } else if (_graceTimer != null && _graceTimer!.isActive) {
      // If we are in the grace window, and the new text caused us to LOSE the split index
      // (e.g. they typed a quote mark that opened a dialogue block)
      // we cancel the grace timer and wait.
      _graceTimer?.cancel();
    }
  }

  int _findSplitIndex() {
    // Priority:
    // 1. Paragraph break \n\n
    // 2. Sentence ending (., !, ?) followed by space or newline
    // 3. Semicolon or Colon followed by space
    // 4. Comma followed by space (only if buffer > commaSplitThreshold)
    
    int bestIndex = -1;
    bool insideQuotes = _insideQuotes;
    
    for (int i = 0; i < _buffer.length; i++) {
      final char = _buffer[i];
      if (char == '"' || char == '“' || char == '”') {
        insideQuotes = !insideQuotes;
        // If a quote just closed, and we have sentence punctuation right before or inside it, 
        // it's a great split point. (e.g., "I don't know," she whispered. -> we split after whispered.)
      }
      
      if (insideQuotes) continue; // Do not split inside dialogue
      
      final isLastChar = i == _buffer.length - 1;
      final nextChar = isLastChar ? '' : _buffer[i + 1];
      final isFollowedBySpace = isLastChar || nextChar == ' ' || nextChar == '\n';

      if (char == '\n' && nextChar == '\n') {
        bestIndex = i + 2;
        break; // Highest priority, take immediately
      }
      
      if ((char == '.' || char == '!' || char == '?') && isFollowedBySpace) {
        bestIndex = i + 1;
      } else if ((char == ';' || char == ':') && isFollowedBySpace) {
        bestIndex = i + 1;
      } else if (char == ',' && isFollowedBySpace && i >= commaSplitThreshold) {
        bestIndex = i + 1;
      }
    }
    
    // Check if we found multiple sentences in the buffer.
    // If the index we found is far enough along, it means we merged something.
    return bestIndex;
  }

  void _emitNearestSafeBoundary() {
    // Flush timeout occurred. Try to find any space after minChunkLength.
    int bestIndex = _findSplitIndex();
    if (bestIndex == -1 || bestIndex < minChunkLength) {
       // Just find a comma or space
       bool insideQuotes = _insideQuotes;
       for (int i = 0; i < _buffer.length; i++) {
         final char = _buffer[i];
         if (char == '"' || char == '“' || char == '”') insideQuotes = !insideQuotes;
         if (i >= minChunkLength && !insideQuotes && (char == ',' || char == ' ')) {
            bestIndex = i + 1;
            break;
         }
       }
    }
    
    if (bestIndex != -1 && bestIndex > 0) {
      if (onTimeoutFlushMetrics != null) onTimeoutFlushMetrics!();
      _emitExtracted(bestIndex);
    } else {
      if (onTimeoutFlushMetrics != null) onTimeoutFlushMetrics!();
      _emitBuffer(force: true);
    }
  }

  void _forceSplit() {
    // Maximum length exceeded. Force split at nearest space walking backwards.
    int splitAt = _buffer.lastIndexOf(' ');
    if (splitAt == -1 || splitAt < minChunkLength) {
       splitAt = _buffer.length; // No space, just chop
    } else {
       splitAt += 1; // Include the space
    }
    if (onForceSplitMetrics != null) onForceSplitMetrics!();
    _emitExtracted(splitAt);
  }

  void _emitExtracted(int endIndex) {
    _graceTimer?.cancel();
    if (endIndex > _buffer.length) endIndex = _buffer.length;
    final chunk = _buffer.substring(0, endIndex);
    _buffer = _buffer.substring(endIndex);
    
    for (int i = 0; i < chunk.length; i++) {
       final char = chunk[i];
       if (char == '"' || char == '“' || char == '”') {
         _insideQuotes = !_insideQuotes;
       }
    }
    
    final cleanChunk = _sanitizeMarkdown(chunk);
    if (cleanChunk.trim().isNotEmpty) {
      // Metric: if the chunk contains more than one sentence ending, it means we merged sentences
      int sentenceEndings = RegExp(r'[.!?]\s').allMatches(chunk).length;
      if (sentenceEndings > 1 && onMergeMetrics != null) {
        onMergeMetrics!();
      }
      onChunkEmitted(cleanChunk.trim());
    }
  }

  void _emitBuffer({bool force = false}) {
    if (_buffer.trim().isNotEmpty) {
      // Update quote state for everything in the buffer
      for (int i = 0; i < _buffer.length; i++) {
        final char = _buffer[i];
        if (char == '"' || char == '“' || char == '”') {
          _insideQuotes = !_insideQuotes;
        }
      }

      final cleanChunk = _sanitizeMarkdown(_buffer);
      if (cleanChunk.trim().isNotEmpty) {
        onChunkEmitted(cleanChunk.trim());
      }
    }
    _buffer = '';
  }

  String _sanitizeMarkdown(String text) {
    // Remove emphasis markers
    text = text.replaceAll(RegExp(r'\*\*|\*|__|~'), '');
    // Remove headers
    text = text.replaceAll(RegExp(r'^#+\s+', multiLine: true), '');
    // Remove blockquotes markers
    text = text.replaceAll(RegExp(r'^>\s+', multiLine: true), '');
    // Remove inline code
    text = text.replaceAll(RegExp(r'`'), '');
    
    // Markdown tables are too complex for simple regex without breaking text. 
    // Usually they have pipes '|'. We can strip leading/trailing pipes.
    text = text.replaceAll(RegExp(r'\|\s*'), ' ');
    text = text.replaceAll(RegExp(r'\s*\|'), ' ');
    
    // Clean up multiple spaces left by replacements
    text = text.replaceAll(RegExp(r'\s{2,}'), ' ');
    
    return text;
  }
}
