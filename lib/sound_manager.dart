import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;
  SoundManager._internal();

  final Map<String, AudioPlayer> _players = {};
  bool soundEnabled = true;

  Future<void> init() async {
    _players['collect'] = AudioPlayer();
    _players['jump'] = AudioPlayer();
    _players['hit'] = AudioPlayer();
    _players['gameover'] = AudioPlayer();
  }

  Future<void> play(String sound) async {
    if (!soundEnabled) return;
    try {
      final player = _players[sound];
      if (player != null) {
        await player.stop();

        await player.play(AssetSource('sounds/$sound.mp3'));
      }
    } catch (e) {
      print('Error playing sound: $e');
    }
  }

  void dispose() {
    for (var player in _players.values) {
      player.dispose();
    }
  }
}
