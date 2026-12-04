import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/features/home/streak_provider.dart';
import 'package:naik_level/features/quests/quest_providers.dart';

/// Ringkasan streak & quest hari ini (PRD F2-AC4, F9-AC4).
class StreakQuestRow extends ConsumerWidget {
  const StreakQuestRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(streakProvider);
    final questsAsync = ref.watch(dailyQuestSummaryProvider);

    final streakDays = streakAsync.value?.currentDays ?? 0;
    final quests = questsAsync.value;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _SummaryTile(
            icon: Icons.local_fire_department,
            label: 'STREAK',
            value: '$streakDays hari',
            color: PixelColors.statDis,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            icon: Icons.flag,
            label: 'QUEST HARI INI',
            value: '${quests?.done ?? 0}/${quests?.total ?? 0}',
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
