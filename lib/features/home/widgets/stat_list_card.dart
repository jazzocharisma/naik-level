import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/core/widgets/pixel_progress_bar.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';

/// Daftar 6 stat dengan level dan progress bar (PRD F2-AC2).
class StatListCard extends StatelessWidget {
  const StatListCard({required this.stats, super.key});

  final List<StatProgress> stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PixelPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('STAT', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          for (var i = 0; i < stats.length; i++) ...[
            InkWell(
              onTap: () =>
                  context.push(AppRoutes.stat, extra: stats[i].statKey),
              child: _StatRow(progress: stats[i]),
            ),
            if (i < stats.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.progress});

  final StatProgress progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = colorForStat(progress.statKey);
    final xpLabel = progress.isMaxLevel
        ? 'MAX'
        : '${progress.xpIntoLevel}/${progress.xpNeededForNext} XP';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(iconForStat(progress.statKey), size: 18, color: color),
            const SizedBox(width: 8),
            Text(
              progress.statKey.code,
              style: TextStyle(
                fontFamily: PixelFonts.heading,
                fontSize: 10,
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                progress.statKey.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ),
            Text(
              'LV ${progress.level}',
              style: textTheme.bodySmall?.copyWith(
                color: PixelColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        PixelProgressBar(
          value: progress.fraction,
          color: color,
          segments: 10,
          height: 16,
          animate: true,
          semanticLabel: '${progress.statKey.code} level ${progress.level}',
        ),
        const SizedBox(height: 3),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            xpLabel,
            style: textTheme.bodySmall?.copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
