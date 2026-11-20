import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/insight_engine.dart';

class InsightCard extends StatelessWidget {
  const InsightCard({required this.insight, super.key});

  final Insight insight;

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      child: Row(
        children: [
          Icon(_iconForCategory(insight.category), color: PixelColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              insight.message,
              style: const TextStyle(color: PixelColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForCategory(InsightCategory category) {
    switch (category) {
      case InsightCategory.statGrowth: return Icons.trending_up;
      case InsightCategory.statWarning: return Icons.warning_amber_rounded;
      case InsightCategory.budget: return Icons.account_balance_wallet;
      case InsightCategory.productivity: return Icons.flash_on;
      case InsightCategory.streak: return Icons.local_fire_department;
      case InsightCategory.quest: return Icons.assignment;
      case InsightCategory.achievement: return Icons.emoji_events;
    }
  }
}
