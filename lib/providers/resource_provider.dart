import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/resource.dart';
import 'log_provider.dart';

class ResourceProvider with ChangeNotifier {
  List<ResourceItem> _items = [];

  List<ResourceItem> get items => List.unmodifiable(_items);

  ResourceProvider() {
    // Constructor is sync, init will be called separately
  }

  Future<void> init() async {
    await load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('study_resources') ?? [];
    _items = raw.map((s) => ResourceItem.fromJson(jsonDecode(s))).toList();
    notifyListeners();
  }

  Future<void> add(ResourceItem item, {BuildContext? context}) async {
    _items.insert(0, item);
    await _save();
    notifyListeners();
    
    // Check for newly unlocked badges if context is provided
    if (context != null) {
      context.read<LogProvider>().checkForNewlyUnlockedBadge(context);
    }
  }

  Future<void> update(ResourceItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i >= 0) _items[i] = item;
    await _save();
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = _items.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('study_resources', raw);
  }

  String exportJson() {
    final list = _items.map((e) => e.toJson()).toList();
    return jsonEncode({'exportedAt': DateTime.now().toIso8601String(), 'resources': list});
  }

  Future<void> importJson(String jsonStr) async {
    final doc = jsonDecode(jsonStr);
    final list = (doc['resources'] as List).map((e) => ResourceItem.fromJson(e)).toList();
    _items = list;
    await _save();
    notifyListeners();
  }
}