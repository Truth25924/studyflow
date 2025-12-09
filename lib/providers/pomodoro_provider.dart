import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PomodoroProvider with ChangeNotifier {
  int _studyMinutes = 25;
  int _breakMinutes = 5;
  bool running = false;
  bool isBreak = false;
  Timer? _timer;
  int _secondsLeft = 0;
  int _actualStudySeconds = 0;
  DateTime? _sessionStartTime;

  int get studyMinutes => _studyMinutes;
  set studyMinutes(int value) {
    _studyMinutes = value;
    _saveSettings();
    notifyListeners();
  }

  int get breakMinutes => _breakMinutes;
  set breakMinutes(int value) {
    _breakMinutes = value;
    _saveSettings();
    notifyListeners();
  }

  int get secondsLeft => _secondsLeft;

  int get actualStudySeconds => _actualStudySeconds;
  set actualStudySeconds(int value) => _actualStudySeconds = value;

  PomodoroProvider() {
    // Constructor is sync, init will be called separately
  }

  Future<void> init() async {
    await _loadSettings();
  }

  String get timeFormatted {
    final minutes = _secondsLeft ~/ 60;
    final seconds = _secondsLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void start() {
    if (running) return;
    running = true;
    _secondsLeft = (isBreak ? breakMinutes : studyMinutes) * 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    if (!isBreak) {
      _sessionStartTime = DateTime.now();
    }
    notifyListeners();
  }

  void pause() {
    if (!running) return;
    running = false;
    _timer?.cancel();
    if (!isBreak && _sessionStartTime != null) {
      _actualStudySeconds += DateTime.now().difference(_sessionStartTime!).inSeconds;
      _sessionStartTime = null;
    }
    notifyListeners();
  }

  void reset() {
    running = false;
    _timer?.cancel();
    _secondsLeft = (isBreak ? breakMinutes : studyMinutes) * 60;
    _sessionStartTime = null;
    notifyListeners();
  }

  void _tick(Timer timer) {
    if (_secondsLeft > 0) {
      _secondsLeft--;
    } else {
      running = false;
      if (!isBreak && _sessionStartTime != null) {
        _actualStudySeconds += DateTime.now().difference(_sessionStartTime!).inSeconds;
        _sessionStartTime = null;
      }
      isBreak = !isBreak;
      _timer?.cancel();
    }
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _studyMinutes = prefs.getInt('studyMinutes') ?? 25;
    _breakMinutes = prefs.getInt('breakMinutes') ?? 5;
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('studyMinutes', studyMinutes);
    await prefs.setInt('breakMinutes', breakMinutes);
  }
}