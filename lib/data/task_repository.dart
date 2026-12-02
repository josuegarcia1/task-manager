import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/task.dart';

abstract class TaskRepository {
  Future<List<Task>?> load();
  Future<void> save(List<Task> tasks);
}
class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this.preferences);
  final SharedPreferences preferences;
  static const key = 'task_manager.tasks.v1';
  @override
  Future<List<Task>?> load() async {
    final raw = preferences.getString(key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as Map<String,dynamic>;
    if (decoded['version'] != 1) throw const FormatException('Versión no compatible');
    return (decoded['tasks'] as List).map((e) => Task.fromJson(Map<String,dynamic>.from(e as Map))).toList();
  }
  @override
  Future<void> save(List<Task> tasks) async {
    final ok = await preferences.setString(key, jsonEncode({'version':1,'tasks':tasks.map((t)=>t.toJson()).toList()}));
    if (!ok) throw StateError('No se pudieron guardar los datos');
  }
}
