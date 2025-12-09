import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/flashcard.dart';
import 'log_provider.dart';

class FlashcardProvider with ChangeNotifier {
  List<FlashcardSubject> _subjects = [];

  List<FlashcardSubject> get subjects => _subjects;

  FlashcardProvider() {
    // Constructor is sync, init will be called separately
  }

  Future<void> init() async {
    await loadFromStorage();
  }

  void addSubject(String name, {BuildContext? context}) {
    if (!_subjects.any((s) => s.subject == name)) {
      _subjects.add(FlashcardSubject(subject: name, cards: []));
      saveToStorage();
      notifyListeners();

      if (context != null) {
        final logProvider = context.read<LogProvider>();
        logProvider.setHasUsedFlashcards();
        logProvider.checkForNewlyUnlockedBadge(context);
      }
    }
  }

  void addFlashcard(String subject, Flashcard card) {
    final sub = _subjects.firstWhere((s) => s.subject == subject);
    sub.cards.add(card);
    saveToStorage();
    notifyListeners();
  }

  void deleteFlashcard(String subject, String cardId) {
    final sub = _subjects.firstWhere((s) => s.subject == subject);
    sub.cards.removeWhere((c) => c.id == cardId);
    saveToStorage();
    notifyListeners();
  }

  void updateFlashcard(String subject, Flashcard updatedCard) {
    final sub = _subjects.firstWhere((s) => s.subject == subject);
    final index = sub.cards.indexWhere((c) => c.id == updatedCard.id);
    if (index != -1) {
      sub.cards[index] = updatedCard;
      saveToStorage();
      notifyListeners();
    }
  }

  void deleteSubject(String subject) {
    _subjects.removeWhere((s) => s.subject == subject);
    saveToStorage();
    notifyListeners();
  }

  List<Flashcard> getShuffled(String subject) {
    final sub = _subjects.firstWhere((s) => s.subject == subject);
    final shuffled = List<Flashcard>.from(sub.cards)..shuffle();
    return shuffled;
  }

  Future<void> saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _subjects.map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList('flashcards', data);
  }

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('flashcards') ?? [];
    _subjects =
        list.map((s) => FlashcardSubject.fromJson(jsonDecode(s))).toList();
    notifyListeners();
  }
}