import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'log_provider.dart';

class MusicProvider with ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool _hasPlayedMusic = false;

  bool get isPlaying => _isPlaying;
  bool get hasPlayedMusic => _hasPlayedMusic;

  MusicProvider() {
    _loadMusicHistory();
  }

  Future<void> _loadMusicHistory() async {
    final prefs = await SharedPreferences.getInstance();
    _hasPlayedMusic = prefs.getBool('has_played_music') ?? false;
    notifyListeners();
  }

  Future<void> _saveMusicHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_played_music', _hasPlayedMusic);
  }

  Future<void> toggleMusic(BuildContext context) async {
    if (_isPlaying) {
      await _player.pause();
      _isPlaying = false;
    } else {
      await _player.play(AssetSource("bg.mp3"), volume: 0.4);
      _isPlaying = true;
      if (!_hasPlayedMusic) {
        _hasPlayedMusic = true;
        await _saveMusicHistory();
        // Check for newly unlocked badges
        context.read<LogProvider>().checkForNewlyUnlockedBadge(context);
      }
    }
    notifyListeners();
  }
}