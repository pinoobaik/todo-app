import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class TaskStorageService {
  static const String _boxName = 'tasks';
  late Box<Task> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }
    _box = await Hive.openBox<Task>(_boxName);
  }

  List<Task> getAllTasks() {
  if (!_box.isOpen) {
    throw Exception("Hive box belum diinisialisasi");
  }
  return _box.values.toList();
}

  Future<void> addTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  // Listen to changes via ValueListenable
  ValueListenable<Box<Task>> get listenable => _box.listenable();
}