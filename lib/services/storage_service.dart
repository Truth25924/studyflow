import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _schedulesKey = 'schedules';
  static const _logsKey = 'logs';

  Future<List<String>> _getStringList(String key) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getStringList(key) ?? [];
  }

  Future<void> saveStringList(String key, List<String> list) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(key, list);
  }

  Future<List<String>> getSchedules() => _getStringList(_schedulesKey);
  Future<void> saveSchedules(List<String> s) => saveStringList(_schedulesKey, s);

  Future<List<String>> getLogs() => _getStringList(_logsKey);
  Future<void> saveLogs(List<String> s) => saveStringList(_logsKey, s);
}