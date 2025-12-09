import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDark = false;

  ThemeProvider() {
    // Constructor is sync, init will be called separately
  }

  Future<void> init() async {
    await _loadTheme();
  }

  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    _saveTheme(); 
    notifyListeners();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('isDark') ?? false;
    notifyListeners();
  }
  void _saveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDark', _isDark);
  }
}