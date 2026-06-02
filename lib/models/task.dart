// lib/models/task.dart

enum TaskPriority { baixa, media, alta }

enum TaskStatus { pendente, emAndamento, concluida }

class Task {
  final int? id;
  final String titulo;
  final String descricao;
  final TaskPriority prioridade;
  final TaskStatus status;
  final DateTime dataCriacao;
  final DateTime? dataConclusao;
  final String categoria;

  Task({
    this.id,
    required this.titulo,
    required this.descricao,
    required this.prioridade,
    required this.status,
    required this.dataCriacao,
    this.dataConclusao,
    required this.categoria,
  });

  /// Converte para Map para persistência no SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'prioridade': prioridade.index,
      'status': status.index,
      'data_criacao': dataCriacao.toIso8601String(),
      'data_conclusao': dataConclusao?.toIso8601String(),
      'categoria': categoria,
    };
  }

  /// Reconstrói Task a partir de um Map do banco
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      descricao: map['descricao'] as String,
      prioridade: TaskPriority.values[map['prioridade'] as int],
      status: TaskStatus.values[map['status'] as int],
      dataCriacao: DateTime.parse(map['data_criacao'] as String),
      dataConclusao: map['data_conclusao'] != null
          ? DateTime.parse(map['data_conclusao'] as String)
          : null,
      categoria: map['categoria'] as String,
    );
  }

  /// Cria cópia com campos opcionalmente alterados
  Task copyWith({
    int? id,
    String? titulo,
    String? descricao,
    TaskPriority? prioridade,
    TaskStatus? status,
    DateTime? dataCriacao,
    DateTime? dataConclusao,
    bool clearDataConclusao = false,
    String? categoria,
  }) {
    return Task(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      prioridade: prioridade ?? this.prioridade,
      status: status ?? this.status,
      dataCriacao: dataCriacao ?? this.dataCriacao,
      dataConclusao:
          clearDataConclusao ? null : (dataConclusao ?? this.dataConclusao),
      categoria: categoria ?? this.categoria,
    );
  }

  @override
  String toString() =>
      'Task{id: $id, titulo: $titulo, status: $status, prioridade: $prioridade}';
}
