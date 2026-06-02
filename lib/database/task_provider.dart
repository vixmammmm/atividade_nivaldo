// lib/database/task_provider.dart

import 'package:flutter/foundation.dart';
import '../models/task.dart';
import 'database_helper.dart';

class TaskProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Task> _tasks = [];
  Map<String, int> _stats = {};
  bool _isLoading = false;
  String _searchQuery = '';
  TaskStatus? _filterStatus;
  TaskPriority? _filterPriority;

  List<Task> get tasks => _tasks;
  Map<String, int> get stats => _stats;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  TaskStatus? get filterStatus => _filterStatus;
  TaskPriority? get filterPriority => _filterPriority;
  bool get hasActiveFilter => _filterStatus != null || _filterPriority != null;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_searchQuery.isNotEmpty) {
        _tasks = await _db.searchTasks(_searchQuery);
      } else if (_filterStatus != null) {
        _tasks = await _db.getTasksByStatus(_filterStatus!);
      } else if (_filterPriority != null) {
        _tasks = await _db.getTasksByPriority(_filterPriority!);
      } else {
        _tasks = await _db.getAllTasks();
      }
      _stats = await _db.getTaskStats();
    } catch (e) {
      debugPrint('Erro ao carregar tarefas: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTask(Task task) async {
    try {
      await _db.insertTask(task);
      await loadTasks();
      return true;
    } catch (e) {
      debugPrint('Erro ao adicionar tarefa: $e');
      return false;
    }
  }

  Future<bool> updateTask(Task task) async {
    try {
      await _db.updateTask(task);
      await loadTasks();
      return true;
    } catch (e) {
      debugPrint('Erro ao atualizar tarefa: $e');
      return false;
    }
  }

  Future<void> toggleTaskStatus(Task task) async {
    final novoStatus = switch (task.status) {
      TaskStatus.pendente => TaskStatus.emAndamento,
      TaskStatus.emAndamento => TaskStatus.concluida,
      TaskStatus.concluida => TaskStatus.pendente,
    };
    await _db.updateTaskStatus(task.id!, novoStatus);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    await loadTasks();
  }

  Future<int> deleteCompletedTasks() async {
    final count = await _db.deleteCompletedTasks();
    await loadTasks();
    return count;
  }

  void setStatusFilter(TaskStatus? status) {
    _filterStatus = status;
    _filterPriority = null;
    _searchQuery = '';
    loadTasks();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _filterPriority = priority;
    _filterStatus = null;
    _searchQuery = '';
    loadTasks();
  }

  void search(String query) {
    _searchQuery = query;
    _filterStatus = null;
    _filterPriority = null;
    loadTasks();
  }

  void clearFilters() {
    _filterStatus = null;
    _filterPriority = null;
    _searchQuery = '';
    loadTasks();
  }
}
