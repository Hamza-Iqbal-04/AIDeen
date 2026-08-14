import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioPlaybackServiceProvider = Provider<AudioPlaybackService>((ref) {
  final service = AudioPlaybackService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

class AudioPlaybackService {
  final AudioPlayer _player = AudioPlayer();
  String? _currentPath;
  
  Stream<PlayerState> get onPlayerStateChanged => _player.onPlayerStateChanged;

  Future<void> playLocalFile(String path) async {
    if (_currentPath == path && _player.state == PlayerState.playing) {
      // Already playing this file
      return;
    }
    _currentPath = path;
    await _player.stop(); // Stop any existing playback
    await _player.play(DeviceFileSource(path));
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.resume();
  }

  Future<void> stop() async {
    _currentPath = null;
    await _player.stop();
  }

  void dispose() {
    _player.dispose();
  }
}
