// lib/database/database_helper.dart

import 'package:hive/hive.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static const String _boxName = 'tasks';

  Box get _box => Hive.box(_boxName);

  // Gera um ID único baseado no timestamp
  int _generateId() {
    return DateTime.now().millisecondsSinceEpoch;
  }

  // ─── CREATE ─────────────────────────────────────────────────

  Future<int> insertTask(Task task) async {
    final id = _generateId();
    final map = task.toMap();
    map['id'] = id;
    await _box.put(id.toString(), map);

    // Insere dados de exemplo na primeira execução
    if (_box.length == 1) await _insertSampleData();

    return id;
  }

  Future<void> _insertSampleData() async {
    final samples = [
      Task(
        titulo: 'Estudar Flutter',
        descricao: 'Aprender desenvolvimento mobile com Flutter e Dart',
        prioridade: TaskPriority.alta,
        status: TaskStatus.emAndamento,
        dataCriacao: DateTime.now().subtract(const Duration(days: 2)),
        categoria: 'Estudos',
      ),
      Task(
        titulo: 'Implementar banco de dados',
        descricao: 'Integrar Hive como banco local no aplicativo',
        prioridade: TaskPriority.alta,
        status: TaskStatus.concluida,
        dataCriacao: DateTime.now().subtract(const Duration(days: 5)),
        dataConclusao: DateTime.now().subtract(const Duration(days: 1)),
        categoria: 'Desenvolvimento',
      ),
      Task(
        titulo: 'Criar tela de listagem',
        descricao:
            'Desenvolver a tela principal com lista de tarefas e filtros',
        prioridade: TaskPriority.media,
        status: TaskStatus.pendente,
        dataCriacao: DateTime.now(),
        categoria: 'Desenvolvimento',
      ),
    ];

    for (final task in samples) {
      final id = _generateId() + samples.indexOf(task);
      final map = task.toMap();
      map['id'] = id;
      await _box.put(id.toString(), map);
    }
  }

  // ─── READ ────────────────────────────────────────────────────

  Future<List<Task>> getAllTasks() async {
    final tasks = _box.values
        .map((e) => Task.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    tasks.sort((a, b) => b.dataCriacao.compareTo(a.dataCriacao));
    return tasks;
  }

  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    final all = await getAllTasks();
    return all.where((t) => t.status == status).toList();
  }

  Future<List<Task>> getTasksByPriority(TaskPriority priority) async {
    final all = await getAllTasks();
    return all.where((t) => t.prioridade == priority).toList();
  }

  Future<List<Task>> searchTasks(String query) async {
    final all = await getAllTasks();
    final q = query.toLowerCase();
    return all
        .where((t) =>
            t.titulo.toLowerCase().contains(q) ||
            t.descricao.toLowerCase().contains(q) ||
            t.categoria.toLowerCase().contains(q))
        .toList();
  }

  Future<Map<String, int>> getTaskStats() async {
    final all = await getAllTasks();
    return {
      'total': all.length,
      'pendentes': all.where((t) => t.status == TaskStatus.pendente).length,
      'emAndamento':
          all.where((t) => t.status == TaskStatus.emAndamento).length,
      'concluidas': all.where((t) => t.status == TaskStatus.concluida).length,
    };
  }

  // ─── UPDATE ──────────────────────────────────────────────────

  Future<int> updateTask(Task task) async {
    await _box.put(task.id.toString(), task.toMap());
    return 1;
  }

  Future<int> updateTaskStatus(int id, TaskStatus status) async {
    final raw = _box.get(id.toString());
    if (raw == null) return 0;
    final map = Map<String, dynamic>.from(raw as Map);
    map['status'] = status.index;
    map['data_conclusao'] = status == TaskStatus.concluida
        ? DateTime.now().toIso8601String()
        : null;
    await _box.put(id.toString(), map);
    return 1;
  }

  // ─── DELETE ──────────────────────────────────────────────────

  Future<int> deleteTask(int id) async {
    await _box.delete(id.toString());
    return 1;
  }

  Future<int> deleteCompletedTasks() async {
    final all = await getAllTasks();
    final concluidas =
        all.where((t) => t.status == TaskStatus.concluida).toList();
    for (final t in concluidas) {
      await _box.delete(t.id.toString());
    }
    return concluidas.length;
  }
}
