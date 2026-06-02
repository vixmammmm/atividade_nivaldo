// lib/widgets/stats_card.dart

import 'package:flutter/material.dart';

class StatsCard extends StatelessWidget {
  final Map<String, int> stats;
  const StatsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    final total = stats['total'] ?? 0;
    final concluidas = stats['concluidas'] ?? 0;
    final progress = total > 0 ? concluidas / total : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF1A1F35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _stat('${stats['total'] ?? 0}', 'Total', const Color(0xFF94A3B8)),
            _divider(),
            _stat('${stats['pendentes'] ?? 0}', 'Pendentes',
                const Color(0xFF94A3B8)),
            _divider(),
            _stat('${stats['emAndamento'] ?? 0}', 'Andamento',
                const Color(0xFF6366F1)),
            _divider(),
            _stat('${stats['concluidas'] ?? 0}', 'Concluídas',
                const Color(0xFF22C55E)),
          ],
        ),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Progresso geral',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          Text('${(progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                  color: Color(0xFF22C55E),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation(Color(0xFF22C55E)),
            minHeight: 6,
          ),
        ),
      ]),
    );
  }

  Widget _stat(String value, String label, Color color) => Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      );

  Widget _divider() =>
      Container(height: 32, width: 1, color: Colors.white.withOpacity(0.08));
}
