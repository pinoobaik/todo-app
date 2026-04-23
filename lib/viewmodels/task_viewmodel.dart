import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/task_storage_service.dart';

enum TaskFilter { all, active, completed }

class TaskViewModel extends ChangeNotifier {
  final TaskStorageService _storageService;
  final Uuid _uuid = const Uuid();

  List<Task> _tasks = [];
  TaskFilter _currentFilter = TaskFilter.all;
  String _searchQuery = '';
  bool _isLoading = false;

  TaskViewModel(this._storageService);

  // Getters
  bool get isLoading => _isLoading;
  TaskFilter get currentFilter => _currentFilter;
  String get searchQuery => _searchQuery;

  List<Task> get filteredTasks {
    List<Task> result = List.from(_tasks);

    // Apply filter
    switch (_currentFilter) {
      case TaskFilter.active:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case TaskFilter.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case TaskFilter.all:
        break;
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              (t.description
                      ?.toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ??
                  false))
          .toList();
    }

    // Sort: incomplete first, then by priority (desc), then by date (desc)
    result.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.priority != b.priority) {
        return b.priority.compareTo(a.priority);
      }
      return b.createdAt.compareTo(a.createdAt);
    });

    return result;
  }

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get activeCount => _tasks.where((t) => !t.isCompleted).length;

  // Initialize and load tasks from storage
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = _storageService.getAllTasks();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new task
  Future<void> addTask({
    required String title,
    String? description,
    int priority = 1,
  }) async {
    if (title.trim().isEmpty) return;

    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      description: description?.trim().isEmpty ?? true
          ? null
          : description?.trim(),
      createdAt: DateTime.now(),
      priority: priority,
    );

    await _storageService.addTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  // Toggle task completion
  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = _tasks[index];
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );

    await _storageService.updateTask(updatedTask);
    _tasks[index] = updatedTask;
    notifyListeners();
  }

  // Edit an existing task
  Future<void> editTask({
    required String id,
    required String title,
    String? description,
    int? priority,
  }) async {
    if (title.trim().isEmpty) return;

    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final updatedTask = _tasks[index].copyWith(
      title: title.trim(),
      description: description?.trim().isEmpty ?? true
          ? null
          : description?.trim(),
      priority: priority,
    );

    await _storageService.updateTask(updatedTask);
    _tasks[index] = updatedTask;
    notifyListeners();
  }

  // Delete a task
  Future<void> deleteTask(String id) async {
    await _storageService.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Delete all completed tasks
  Future<void> clearCompleted() async {
    final completed = _tasks.where((t) => t.isCompleted).toList();
    for (final task in completed) {
      await _storageService.deleteTask(task.id);
    }
    _tasks.removeWhere((t) => t.isCompleted);
    notifyListeners();
  }

  // Set filter
  void setFilter(TaskFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}