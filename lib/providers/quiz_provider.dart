import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz.dart';
import 'log_provider.dart';

class QuizProvider with ChangeNotifier {
  List<Quiz> _quizzes = [];
  Map<String, int> _scores = {}; 

  List<Quiz> get quizzes => _quizzes;
  Map<String, int> get scores => _scores;

  QuizProvider() {
    _loadDefaultQuizzes(); 
  }

  Future<void> init() async {
    await _loadData();
    await _loadQuizzes();
  }

  void _loadDefaultQuizzes() {
    _quizzes = [
      Quiz(
        id: "quiz1",
        title: "Basic IT Quiz",
        subject: "IT",
        questions: [
          Question(
            id: "q1",
            question: "What does CPU stand for?",
            choices: [
              "Central Processing Unit",
              "Computer Power Unit",
              "Central Performance Utility",
              "Compute Process Usage"
            ],
            answerIndex: 0,
            explanation: "The CPU handles most instructions in a computer.",
          ),
        ],
      ),
    ];
  }

  void addQuiz(Quiz quiz) {
    _quizzes.add(quiz);
    notifyListeners();
    _saveQuizzes();
  }

  void updateQuiz(Quiz updatedQuiz) {
    final index = _quizzes.indexWhere((q) => q.id == updatedQuiz.id);
    if (index != -1) {
      _quizzes[index] = updatedQuiz;
      notifyListeners();
      _saveQuizzes();
    }
  }

  void deleteQuiz(String id) {
    _quizzes.removeWhere((q) => q.id == id);
    notifyListeners();
    _saveQuizzes();
  }

  Future<void> _saveQuizzes() async {
    final prefs = await SharedPreferences.getInstance();
    final quizzesJson = _quizzes.map((q) => q.toJson()).toList();
    prefs.setString('quizzes', jsonEncode(quizzesJson));
  }

  Future<void> _loadQuizzes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('quizzes');
    if (saved != null) {
      final quizzesJson = jsonDecode(saved) as List;
      _quizzes.addAll(quizzesJson.map((q) => Quiz.fromJson(q)).toList());
      notifyListeners();
    }
  }

  Future<void> saveScore(String quizId, int score, {BuildContext? context}) async {
    _scores[quizId] = score;
    notifyListeners();
    await _saveData();

    if (context != null) {
      final logProvider = context.read<LogProvider>();
      logProvider.setHasCompletedQuiz();
      logProvider.checkForNewlyUnlockedBadge(context);
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('quiz_scores', jsonEncode(_scores));
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('quiz_scores');

    if (saved != null) {
      _scores = Map<String, int>.from(jsonDecode(saved));
      notifyListeners();
    }
  }
}