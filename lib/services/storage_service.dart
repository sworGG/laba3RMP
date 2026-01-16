import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class StorageService {
  static const String _tasksKey = 'tasks';

  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();

    final tasksJson = tasks.map((task) => task.toJson()).toList();
    final tasksString = jsonEncode(tasksJson);

    await prefs.setString(_tasksKey, tasksString);
  }

  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final tasksString = prefs.getString(_tasksKey);

    if (tasksString == null || tasksString.isEmpty) {
      return [];
    }

    try {
      final tasksJson = jsonDecode(tasksString) as List<dynamic>;
      return tasksJson
          .map((json) => Task.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Ошибка загрузки задач: $e');
      return [];
    }
  }

  Future<void> clearTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tasksKey);
  }
}


