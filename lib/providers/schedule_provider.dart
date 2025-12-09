import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyflow/models/schedule.dart';
import '../services/notification_service.dart';
import 'log_provider.dart';

class ScheduleProvider with ChangeNotifier {
  List<Schedule> _schedules = [];

  List<Schedule> get schedules => _schedules;

  ScheduleProvider() {
    // Constructor is sync, init will be called separately
  }

  Future<void> init() async {
    await loadFromStorage();
  }

  Future<void> addSchedule(Schedule schedule, {BuildContext? context}) async {
    _schedules.add(schedule);
    await _saveToStorage();
    _checkAndNotify(schedule);
    notifyListeners();
    
    if (context != null && _schedules.length == 1) {
      context.read<LogProvider>().checkForNewlyUnlockedBadge(context);
    }
  }

  Future<void> removeSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await _saveToStorage();
    notifyListeners();
  }

  // updateSchedule
  Future<void> updateSchedule(Schedule updated) async {
    final index = _schedules.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _schedules[index] = updated;
      await _saveToStorage(); 
      _checkAndNotify(updated);
      notifyListeners();
    }
  }

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('schedules') ?? [];
    _schedules =
        list.map((str) => Schedule.fromJson(jsonDecode(str))).toList();
    notifyListeners();
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _schedules.map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList('schedules', list);
  }

  void _checkAndNotify(Schedule schedule) {
    final now = DateTime.now();
    if (schedule.scheduledAt.isAfter(now)) {
      NotificationService().scheduleNotification(
        id: schedule.id.hashCode,
        title: 'Study Reminder',
        body: '${schedule.title} • ${schedule.subject}',
        scheduledDate: schedule.scheduledAt,
      );
    }
  }
  void checkDueSchedulesAndNotify() {
    for (var s in _schedules) {
      _checkAndNotify(s);
    }
  }
}