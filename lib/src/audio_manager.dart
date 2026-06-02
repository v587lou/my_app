import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  Future<void> playBackgroundMusic() async {
    if (_isPlaying) return;
    _isPlaying = true;
    try {
      await _audioPlayer.setSource(AssetSource('audio/bgm.mp3'));
      await _audioPlayer.setVolume(0.3);
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('audio/bgm.mp3'));
    } catch (e) {
      _isPlaying = false;
    }
  }

  Future<void> stopBackgroundMusic() async {
    await _audioPlayer.stop();
    _isPlaying = false;
  }

  Future<void> playCardSound() async {
    try {
      AudioPlayer().play(AssetSource('audio/card.mp3'), volume: 0.5);
    } catch (e) {}
  }

  Future<void> playWinSound() async {
    try {
      AudioPlayer().play(AssetSource('audio/win.mp3'), volume: 0.5);
    } catch (e) {}
  }

  Future<void> playLoseSound() async {
    try {
      AudioPlayer().play(AssetSource('audio/lose.mp3'), volume: 0.5);
    } catch (e) {}
  }
}
