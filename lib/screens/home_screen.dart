// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../database/task_provider.dart';
import '../models/task.dart';
import 'task_form_screen.dart';
import 'task_detail_screen.dart';
import '../widgets/stats_card.dart';
import '../widgets/filter_chips.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    // Carrega tarefas assim que a tela é montada
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: _buildAppBar(),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.tasks.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)),
            );
          }
          return Column(
            children: [
              if (_showSearch) _buildSearchBar(provider),
              StatsCard(stats: provider.stats),
              FilterChipsWidget(provider: provider),
              Expanded(
                child: provider.tasks.isEmpty
                    ? _buildEmptyState()
                    : _buildTaskList(provider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(context),
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Tarefa'),
      ),
    );
  }

  // ── AppBar ───────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      title: const Text(
        'Task Manager',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => setState(() => _showSearch = !_showSearch),
          icon: Icon(
            _showSearch ? Icons.search_off : Icons.search,
            color: Colors.white70,
          ),
        ),
        Consumer<TaskProvider>(
          builder: (context, provider, _) => PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            color: const Color(0xFF1E293B),
            onSelected: (value) async {
              if (value == 'clear_done') {
                final count = await provider.deleteCompletedTasks();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('$count tarefas concluídas removidas'),
                    backgroundColor: const Color(0xFF6366F1),
                  ));
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'clear_done',
                child: Row(children: [
                  Icon(Icons.delete_sweep, color: Colors.redAccent, size: 18),
                  SizedBox(width: 8),
                  Text('Limpar concluídas',
                      style: TextStyle(color: Colors.white)),
                ]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Barra de pesquisa ────────────────────────────────────────

  Widget _buildSearchBar(TaskProvider provider) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Pesquisar tarefas...',
          hintStyle: const TextStyle(color: Colors.white38),
          prefixIcon: const Icon(Icons.search, color: Colors.white38),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white38),
                  onPressed: () {
                    _searchController.clear();
                    provider.clearFilters();
                  },
                )
              : null,
          filled: true,
          fillColor: const Color(0xFF1E293B),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: provider.search,
      ),
    );
  }

  // ── Lista de tarefas ─────────────────────────────────────────

  Widget _buildTaskList(TaskProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: provider.tasks.length,
      itemBuilder: (context, i) => _buildTaskCard(provider.tasks[i], provider),
    );
  }

  Widget _buildTaskCard(Task task, TaskProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => _navigateToForm(context, task: task),
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Editar',
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(12)),
            ),
            SlidableAction(
              onPressed: (_) => _confirmDelete(task, provider),
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Excluir',
              borderRadius:
                  const BorderRadius.horizontal(right: Radius.circular(12)),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
          ).then((_) => provider.loadTasks()),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _priorityColor(task.prioridade).withOpacity(0.3),
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Botão de status circular
                GestureDetector(
                  onTap: () => provider.toggleTaskStatus(task),
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: task.status == TaskStatus.concluida
                          ? const Color(0xFF22C55E)
                          : Colors.transparent,
                      border: Border.all(
                          color: _statusColor(task.status), width: 2),
                    ),
                    child: task.status == TaskStatus.concluida
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : task.status == TaskStatus.emAndamento
                            ? const Icon(Icons.hourglass_empty,
                                color: Color(0xFF6366F1), size: 14)
                            : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(
                            task.titulo,
                            style: TextStyle(
                              color: task.status == TaskStatus.concluida
                                  ? Colors.white38
                                  : Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              decoration: task.status == TaskStatus.concluida
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        _priorityBadge(task.prioridade),
                      ]),
                      if (task.descricao.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.descricao,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(children: [
                        _categoryChip(task.categoria),
                        const SizedBox(width: 8),
                        _statusChip(task.status),
                        const Spacer(),
                        Text(
                          DateFormat('dd/MM/yy').format(task.dataCriacao),
                          style: const TextStyle(
                              color: Colors.white30, fontSize: 11),
                        ),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers visuais ──────────────────────────────────────────

  Widget _priorityBadge(TaskPriority p) {
    final (icon, color) = switch (p) {
      TaskPriority.alta => (
          Icons.keyboard_double_arrow_up,
          const Color(0xFFEF4444)
        ),
      TaskPriority.media => (Icons.drag_handle, const Color(0xFFF59E0B)),
      TaskPriority.baixa => (
          Icons.keyboard_double_arrow_down,
          const Color(0xFF22C55E)
        ),
    };
    return Icon(icon, color: color, size: 18);
  }

  Widget _categoryChip(String cat) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF6366F1).withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(cat,
            style: const TextStyle(
                color: Color(0xFF818CF8),
                fontSize: 11,
                fontWeight: FontWeight.w500)),
      );

  Widget _statusChip(TaskStatus s) {
    final (label, color) = switch (s) {
      TaskStatus.pendente => ('Pendente', const Color(0xFF94A3B8)),
      TaskStatus.emAndamento => ('Em andamento', const Color(0xFF6366F1)),
      TaskStatus.concluida => ('Concluída', const Color(0xFF22C55E)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.task_alt, size: 64, color: Colors.white12),
          const SizedBox(height: 16),
          const Text('Nenhuma tarefa encontrada',
              style: TextStyle(color: Colors.white38, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Crie sua primeira tarefa!',
              style: TextStyle(color: Colors.white24, fontSize: 13)),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => _navigateToForm(context),
            icon: const Icon(Icons.add, color: Color(0xFF6366F1)),
            label: const Text('Criar tarefa',
                style: TextStyle(color: Color(0xFF6366F1))),
          ),
        ],
      ),
    );
  }

  // ── Navegação ────────────────────────────────────────────────

  void _navigateToForm(BuildContext context, {Task? task}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    ).then((_) => context.read<TaskProvider>().loadTasks());
  }

  Future<void> _confirmDelete(Task task, TaskProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title:
            const Text('Excluir tarefa', style: TextStyle(color: Colors.white)),
        content: Text('Deseja excluir "${task.titulo}"?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Cancelar', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (confirm == true) await provider.deleteTask(task.id!);
  }

  // ── Cores ─────────────────────────────────────────────────────

  Color _priorityColor(TaskPriority p) => switch (p) {
        TaskPriority.alta => const Color(0xFFEF4444),
        TaskPriority.media => const Color(0xFFF59E0B),
        TaskPriority.baixa => const Color(0xFF22C55E),
      };

  Color _statusColor(TaskStatus s) => switch (s) {
        TaskStatus.pendente => Colors.white24,
        TaskStatus.emAndamento => const Color(0xFF6366F1),
        TaskStatus.concluida => const Color(0xFF22C55E),
      };
}
