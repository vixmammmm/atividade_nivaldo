import 'package:flutter/material.dart';
import '../database/task_provider.dart';
import '../models/task.dart';

class FilterChipsWidget extends StatelessWidget {
  final TaskProvider provider;
  const FilterChipsWidget({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _chip('Todas',
              isSelected: !provider.hasActiveFilter,
              onTap: provider.clearFilters,
              color: const Color(0xFF6366F1)),
          const SizedBox(width: 8),
          _chip('Pendentes',
              isSelected: provider.filterStatus == TaskStatus.pendente,
              onTap: () => provider.setStatusFilter(TaskStatus.pendente),
              color: const Color(0xFF94A3B8)),
          const SizedBox(width: 8),
          _chip('Em andamento',
              isSelected: provider.filterStatus == TaskStatus.emAndamento,
              onTap: () => provider.setStatusFilter(TaskStatus.emAndamento),
              color: const Color(0xFF6366F1)),
          const SizedBox(width: 8),
          _chip('Concluídas',
              isSelected: provider.filterStatus == TaskStatus.concluida,
              onTap: () => provider.setStatusFilter(TaskStatus.concluida),
              color: const Color(0xFF22C55E)),
          const SizedBox(width: 8),
          _chip('🔴 Alta',
              isSelected: provider.filterPriority == TaskPriority.alta,
              onTap: () => provider.setPriorityFilter(TaskPriority.alta),
              color: const Color(0xFFEF4444)),
          const SizedBox(width: 8),
          _chip('🟡 Média',
              isSelected: provider.filterPriority == TaskPriority.media,
              onTap: () => provider.setPriorityFilter(TaskPriority.media),
              color: const Color(0xFFF59E0B)),
          const SizedBox(width: 8),
          _chip('🟢 Baixa',
              isSelected: provider.filterPriority == TaskPriority.baixa,
              onTap: () => provider.setPriorityFilter(TaskPriority.baixa),
              color: const Color(0xFF22C55E)),
        ],
      ),
    );
  }

  Widget _chip(String label,
      {required bool isSelected,
      required VoidCallback onTap,
      required Color color}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.white12,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(label,
            style: TextStyle(
                color: isSelected ? color : Colors.white54,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
      ),
    );
  }
}
