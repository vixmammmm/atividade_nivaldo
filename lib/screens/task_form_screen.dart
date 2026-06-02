// lib/screens/task_form_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/task_provider.dart';
import '../models/task.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = nova tarefa | preenchido = edição

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descController = TextEditingController();

  TaskPriority _prioridade = TaskPriority.media;
  TaskStatus _status = TaskStatus.pendente;
  String _categoria = 'Geral';
  bool _isEditing = false;
  bool _isSaving = false;

  static const _categorias = [
    'Geral',
    'Trabalho',
    'Estudos',
    'Desenvolvimento',
    'Pessoal',
    'Saúde',
    'Finanças',
    'Projetos',
  ];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.task != null;
    if (_isEditing) {
      _tituloController.text = widget.task!.titulo;
      _descController.text = widget.task!.descricao;
      _prioridade = widget.task!.prioridade;
      _status = widget.task!.status;
      _categoria = widget.task!.categoria;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descController.dispose();
    super.dispose();
  }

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
        title: Text(
          _isEditing ? 'Editar Tarefa' : 'Nova Tarefa',
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Título *'),
              _textField(
                controller: _tituloController,
                hint: 'Ex: Implementar tela de login',
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Título obrigatório'
                    : null,
              ),
              const SizedBox(height: 20),
              _label('Descrição'),
              _textField(
                controller: _descController,
                hint: 'Descreva os detalhes da tarefa...',
                maxLines: 4,
              ),
              const SizedBox(height: 20),
              _label('Categoria'),
              _buildCategorySelector(),
              const SizedBox(height: 20),
              _label('Prioridade'),
              _buildPrioritySelector(),
              const SizedBox(height: 20),
              if (_isEditing) ...[
                _label('Status'),
                _buildStatusSelector(),
                const SizedBox(height: 20),
              ],
              const SizedBox(height: 12),
              _buildSaveButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ── Widgets de formulário ────────────────────────────────────

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5)),
      );

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
          filled: true,
          fillColor: const Color(0xFF1E293B),
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF6366F1), width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
          errorStyle: const TextStyle(color: Color(0xFFEF4444)),
        ),
      );

  Widget _buildCategorySelector() => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _categorias.map((cat) {
          final sel = _categoria == cat;
          return GestureDetector(
            onTap: () => setState(() => _categoria = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? const Color(0xFF6366F1) : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel ? const Color(0xFF6366F1) : Colors.white12),
              ),
              child: Text(cat,
                  style: TextStyle(
                      color: sel ? Colors.white : Colors.white60,
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
            ),
          );
        }).toList(),
      );

  Widget _buildPrioritySelector() => Row(
        children: TaskPriority.values.map((p) {
          final sel = _prioridade == p;
          final (label, icon, color) = switch (p) {
            TaskPriority.baixa => (
                'Baixa',
                Icons.keyboard_double_arrow_down,
                const Color(0xFF22C55E)
              ),
            TaskPriority.media => (
                'Média',
                Icons.drag_handle,
                const Color(0xFFF59E0B)
              ),
            TaskPriority.alta => (
                'Alta',
                Icons.keyboard_double_arrow_up,
                const Color(0xFFEF4444)
              ),
          };
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: p != TaskPriority.alta ? 8 : 0),
              child: GestureDetector(
                onTap: () => setState(() => _prioridade = p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        sel ? color.withOpacity(0.15) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: sel ? color : Colors.white12,
                        width: sel ? 1.5 : 1),
                  ),
                  child: Column(children: [
                    Icon(icon, color: sel ? color : Colors.white38, size: 22),
                    const SizedBox(height: 4),
                    Text(label,
                        style: TextStyle(
                            color: sel ? color : Colors.white38,
                            fontSize: 12,
                            fontWeight:
                                sel ? FontWeight.w600 : FontWeight.w400)),
                  ]),
                ),
              ),
            ),
          );
        }).toList(),
      );

  Widget _buildStatusSelector() => Column(
        children: TaskStatus.values.map((s) {
          final sel = _status == s;
          final (label, desc, icon, color) = switch (s) {
            TaskStatus.pendente => (
                'Pendente',
                'Aguardando início',
                Icons.pending_outlined,
                const Color(0xFF94A3B8)
              ),
            TaskStatus.emAndamento => (
                'Em Andamento',
                'Sendo executada',
                Icons.hourglass_empty,
                const Color(0xFF6366F1)
              ),
            TaskStatus.concluida => (
                'Concluída',
                'Finalizada com sucesso',
                Icons.check_circle_outline,
                const Color(0xFF22C55E)
              ),
          };
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => setState(() => _status = s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: sel ? color.withOpacity(0.1) : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: sel ? color : Colors.white12,
                      width: sel ? 1.5 : 1),
                ),
                child: Row(children: [
                  Icon(icon, color: sel ? color : Colors.white38, size: 22),
                  const SizedBox(width: 12),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: TextStyle(
                                color: sel ? color : Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                        Text(desc,
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12)),
                      ]),
                  const Spacer(),
                  Icon(
                    sel ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: sel ? color : Colors.white24,
                    size: 18,
                  ),
                ]),
              ),
            ),
          );
        }).toList(),
      );

  Widget _buildSaveButton() => SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _saveTask,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF6366F1).withOpacity(0.5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : Text(_isEditing ? 'Salvar Alterações' : 'Criar Tarefa',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      );

  // ── Persistência ─────────────────────────────────────────────

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<TaskProvider>();
    bool success;

    if (_isEditing) {
      final updated = widget.task!.copyWith(
        titulo: _tituloController.text.trim(),
        descricao: _descController.text.trim(),
        prioridade: _prioridade,
        status: _status,
        categoria: _categoria,
        dataConclusao: _status == TaskStatus.concluida
            ? (widget.task!.dataConclusao ?? DateTime.now())
            : null,
        clearDataConclusao: _status != TaskStatus.concluida,
      );
      success = await provider.updateTask(updated);
    } else {
      final newTask = Task(
        titulo: _tituloController.text.trim(),
        descricao: _descController.text.trim(),
        prioridade: _prioridade,
        status: TaskStatus.pendente,
        dataCriacao: DateTime.now(),
        categoria: _categoria,
      );
      success = await provider.addTask(newTask);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(success
          ? (_isEditing ? 'Tarefa atualizada!' : 'Tarefa criada!')
          : 'Erro ao salvar tarefa'),
      backgroundColor:
          success ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
    ));

    if (success) Navigator.pop(context);
  }
}
