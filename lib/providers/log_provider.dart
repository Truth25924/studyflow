import 'dart:convert';
import 'package:flutter/material.dart' hide Badge;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../models/study_log.dart';
import '../models/badge.dart' as mybadge;
import '../widgets/badge_unlocked_popup.dart';
import 'quiz_provider.dart';
import 'music_provider.dart';
import 'resource_provider.dart';
import 'schedule_provider.dart';

class LogProvider with ChangeNotifier {
  List<StudyLog> _logs = [];
  List<mybadge.Badge> _previousBadges = [];
  bool _hasCompletedPomodoro = false;
  bool _hasUsedFlashcards = false;
  bool _hasCompletedQuiz = false;

  List<StudyLog> get logs => _logs;

  bool get hasCompletedPomodoro => _hasCompletedPomodoro;

  LogProvider() {
    // Constructor sync
  }

  Future<void> init() async {
    await _loadLogs();
    // Initialize previous badges to avoid showing popup on first load
    _previousBadges = [];
  }

  // Add log
  Future<void> addLog(StudyLog log) async {
    _logs.add(log);
    await _saveLogs();
    notifyListeners();
  }

  // Remove a log by id
  Future<void> removeLog(String id) async {
    _logs.removeWhere((log) => log.id == id);
    await _saveLogs();
    notifyListeners();
  }

  // Update log
  Future<void> updateLog(StudyLog updated) async {
    final index = _logs.indexWhere((log) => log.id == updated.id);
    if (index != -1) {
      _logs[index] = updated;
      await _saveLogs();
      notifyListeners();
    }
  }


  // Save logs SharedPreferences
  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _logs.map((log) => jsonEncode(log.toJson())).toList();
    await prefs.setStringList('study_logs', list);
  }

  // Load logs SharedPreferences
  Future<void> _loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('study_logs') ?? [];

    _logs = list.map((str) => StudyLog.fromJson(jsonDecode(str))).toList();
    notifyListeners();
  }

  List<mybadge.Badge> getBadges(BuildContext context) {
    int sessionCount = _logs.length;

    // Access other providers
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);
    final musicProvider = Provider.of<MusicProvider>(context, listen: false);
    final resourceProvider = Provider.of<ResourceProvider>(context, listen: false);
    final scheduleProvider = Provider.of<ScheduleProvider>(context, listen: false);

    final currentBadges = [
      mybadge.Badge(
        title: "First Steps",
        description: "Make your first study log.",
        unlocked: sessionCount >= 1,
      ),
      mybadge.Badge(
        title: "Quiz Creator",
        description: "Add your first quiz.",
        unlocked: quizProvider.quizzes.length > 1,
      ),
      mybadge.Badge(
        title: "Music Lover",
        description: "Play background music for the first time.",
        unlocked: musicProvider.hasPlayedMusic,
      ),
      mybadge.Badge(
        title: "Resource Collector",
        description: "Add your first study resource.",
        unlocked: resourceProvider.items.isNotEmpty,
      ),
      mybadge.Badge(
        title: "Time Master",
        description: "Complete your first Pomodoro session.",
        unlocked: _hasCompletedPomodoro,
      ),
      mybadge.Badge(
        title: "Planner Pro",
        description: "Add your first schedule.",
        unlocked: scheduleProvider.schedules.isNotEmpty,
      ),
      mybadge.Badge(
        title: "Flashcard Hero",
        description: "Use flashcards for the first time.",
        unlocked: _hasUsedFlashcards,
      ),
      mybadge.Badge(
        title: "Quiz Champion",
        description: "Complete answering a quiz.",
        unlocked: _hasCompletedQuiz,
      ),
    ];

    // Check for newly unlocked badges and show popup
    _checkForNewlyUnlockedBadges(context, currentBadges);

    // Store current state for next comparison
    _previousBadges = List.from(currentBadges);

    return currentBadges;
  }

  void _checkForNewlyUnlockedBadges(BuildContext context, List<mybadge.Badge> currentBadges) {
    if (_previousBadges.isEmpty) {
      // First time, just store the current state
      return;
    }

    for (int i = 0; i < currentBadges.length; i++) {
      final currentBadge = currentBadges[i];
      final previousBadge = _previousBadges[i];
      
      // Check if badge was just unlocked
      if (!previousBadge.unlocked && currentBadge.unlocked) {
        _showBadgeUnlockedPopup(context, currentBadge.title);
      }
    }
  }

  void _showBadgeUnlockedPopup(BuildContext context, String badgeTitle) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => BadgeUnlockedPopup(title: badgeTitle),
      );
    });
  }

  // Method to check if a badge is newly unlocked and show popup
  void checkForNewlyUnlockedBadge(BuildContext context) {
    // Store current state before any changes
    final previousState = List.from(_previousBadges);
    
    // Get current badges to check if any are newly unlocked
    final currentBadges = getBadges(context);
    
    if (previousState.isNotEmpty) {
      for (int i = 0; i < currentBadges.length; i++) {
        final currentBadge = currentBadges[i];
        final previousBadge = previousState[i];
        
        // Check if badge was just unlocked
        if (!previousBadge.unlocked && currentBadge.unlocked) {
          _showBadgeUnlockedPopup(context, currentBadge.title);
          break; // Only show one popup at a time
        }
      }
    }
  }

  // Methods to set completion flags for different badge types
  void setHasCompletedPomodoro() {
    _hasCompletedPomodoro = true;
    notifyListeners();
  }

  void setHasUsedFlashcards() {
    _hasUsedFlashcards = true;
    notifyListeners();
  }

  void setHasCompletedQuiz() {
    _hasCompletedQuiz = true;
    notifyListeners();
  }
}