// lib/screens/task_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../database/task_provider.dart';
import '../models/task.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detalhes',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF6366F1)),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 28),
            if (task.descricao.isNotEmpty) ...[
              _buildSection(
                icon: Icons.description_outlined,
                label: 'Descrição',
                child: Text(task.descricao,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 15, height: 1.6)),
              ),
              const SizedBox(height: 20),
            ],
            _buildSection(
              icon: Icons.info_outline,
              label: 'Informações',
              child: Column(children: [
                _infoRow('Prioridade', _priorityLabel(task.prioridade),
                    _priorityColor(task.prioridade)),
                const Divider(color: Colors.white12, height: 20),
                _infoRow(
                    'Criada em',
                    DateFormat('dd/MM/yyyy HH:mm').format(task.dataCriacao),
                    Colors.white54),
                if (task.dataConclusao != null) ...[
                  const Divider(color: Colors.white12, height: 20),
                  _infoRow(
                      'Concluída em',
                      DateFormat('dd/MM/yyyy HH:mm')
                          .format(task.dataConclusao!),
                      const Color(0xFF22C55E)),
                ],
                const Divider(color: Colors.white12, height: 20),
                _infoRow('Categoria', task.categoria, Colors.white54),
                const Divider(color: Colors.white12, height: 20),
                _infoRow('ID do banco', '#${task.id}', Colors.white30),
              ]),
            ),
            const SizedBox(height: 28),
            _buildStatusButtons(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 56,
          decoration: BoxDecoration(
            color: _priorityColor(task.prioridade),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.titulo,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.3)),
              const SizedBox(height: 6),
              Row(children: [
                _badge(task.categoria, const Color(0xFF6366F1)),
                const SizedBox(width: 8),
                _statusBadge(task.status),
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
      {required IconData icon, required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, color: Colors.white38, size: 16),
          const SizedBox(width: 6),
          Text(label.toUpperCase(),
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2)),
        ]),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value, Color valueColor) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
          Text(value,
              style: TextStyle(
                  color: valueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
        ],
      );

  Widget _buildStatusButtons(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (ctx, provider, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.sync, color: Colors.white38, size: 16),
            SizedBox(width: 6),
            Text('ALTERAR STATUS',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 12),
          Row(
            children: TaskStatus.values.map((s) {
              final isCurrent = task.status == s;
              final (label, color) = switch (s) {
                TaskStatus.pendente => ('Pendente', const Color(0xFF94A3B8)),
                TaskStatus.emAndamento => (
                    'Em Andamento',
                    const Color(0xFF6366F1)
                  ),
                TaskStatus.concluida => ('Concluída', const Color(0xFF22C55E)),
              };
              return Expanded(
                child: Padding(
                  padding:
                      EdgeInsets.only(right: s != TaskStatus.concluida ? 8 : 0),
                  child: GestureDetector(
                    onTap: isCurrent
                        ? null
                        : () async {
                            await provider.updateTask(task.copyWith(status: s));
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? color.withOpacity(0.15)
                            : const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isCurrent ? color : Colors.white12,
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: Text(label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: isCurrent ? color : Colors.white38,
                              fontSize: 12,
                              fontWeight: isCurrent
                                  ? FontWeight.w600
                                  : FontWeight.w400)),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w500)),
      );

  Widget _statusBadge(TaskStatus s) {
    final (label, color) = switch (s) {
      TaskStatus.pendente => ('Pendente', const Color(0xFF94A3B8)),
      TaskStatus.emAndamento => ('Em Andamento', const Color(0xFF6366F1)),
      TaskStatus.concluida => ('Concluída', const Color(0xFF22C55E)),
    };
    return _badge(label, color);
  }

  Color _priorityColor(TaskPriority p) => switch (p) {
        TaskPriority.alta => const Color(0xFFEF4444),
        TaskPriority.media => const Color(0xFFF59E0B),
        TaskPriority.baixa => const Color(0xFF22C55E),
      };

  String _priorityLabel(TaskPriority p) => switch (p) {
        TaskPriority.alta => 'Alta',
        TaskPriority.media => 'Média',
        TaskPriority.baixa => 'Baixa',
      };
}
