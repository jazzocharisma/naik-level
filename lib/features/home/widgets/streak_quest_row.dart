import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';

/// Ringkasan streak & quest hari ini (PRD F2-AC4).
///
/// Sistem streak (F9) dan quest (F6) dibangun di Minggu 4; sampai saat itu
/// nilainya sah-sah saja 0 karena memang belum ada data.
class StreakQuestRow extends StatelessWidget {
  const StreakQuestRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _SummaryTile(
            icon: Icons.local_fire_department,
            label: 'STREAK',
            value: '0 hari',
            color: PixelColors.statDis,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            icon: Icons.flag,
            label: 'QUEST HARI INI',
            value: '0/0',
            color: PixelColors.statInt,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PixelPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(label, style: textTheme.labelSmall),
          const SizedBox(height: 4),
          Text(value, style: textTheme.titleSmall),
        ],
      ),
    );
  }
}
