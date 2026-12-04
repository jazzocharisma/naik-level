import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/stat_day_point.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/features/home/home_providers.dart';
import 'package:naik_level/features/home/stat_detail_providers.dart';

/// Halaman detail satu stat: XP, grafik 30 hari, aktivitas terbaru
/// (PRD F3-AC2).
class StatDetailScreen extends ConsumerWidget {
  const StatDetailScreen({required this.stat, super.key});

  final StatKey stat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final color = colorForStat(stat);
    final progress = ref
        .watch(statsProvider)
        .when(
          data: (list) => list.firstWhere((s) => s.statKey == stat),
          loading: () => null,
          error: (error, stack) => null,
        );
    final history = ref.watch(statHistoryProvider(stat));
    final recentLogs = ref.watch(statActivityLogsProvider(stat));

    final points = history.when(
      data: (list) => list,
      loading: () => const <StatDayPoint>[],
      error: (error, stack) => const <StatDayPoint>[],
    );
    final maxXp = points.fold<int>(0, (m, p) => math.max(m, p.xp));
    final recent = recentLogs.when(
      data: (list) => list.take(10).toList(),
      loading: () => const <ActivityLog>[],
      error: (error, stack) => const <ActivityLog>[],
    );

    return Scaffold(
      appBar: AppBar(title: Text(stat.label, style: textTheme.titleMedium)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(iconForStat(stat), size: 40, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stat.code, style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      progress == null ? '…' : 'LV ${progress.level}',
                      style: const TextStyle(
                        fontFamily: PixelFonts.heading,
                        fontSize: 20,
                        color: PixelColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'TOTAL XP',
            style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 6),
          Text(
            progress == null ? '…' : '${progress.totalXp} XP',
            style: const TextStyle(
              fontFamily: PixelFonts.heading,
              fontSize: 28,
              color: PixelColors.gold,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'GRAFIK 30 HARI',
            style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 8),
          Container(
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: PixelColors.border, width: 2),
            ),
            child: points.isEmpty
                ? const Center(child: Text('Belum ada XP dari log otomatis'))
                : LineChart(
                    LineChartData(
                      backgroundColor: PixelColors.background,
                      titlesData: const FlTitlesData(
                        show: false,
                        leftTitles: AxisTitles(axisNameWidget: null),
                        bottomTitles: AxisTitles(axisNameWidget: null),
                      ),
                      minX: 0,
                      maxX: points.length > 1 ? points.length - 1 : 1,
                      minY: 0,
                      maxY: maxXp == 0 ? 1 : maxXp * 1.15,
                      lineBarsData: [
                        LineChartBarData(
                          isStrokeCapRound: true,
                          spots: [
                            for (var i = 0; i < points.length; i++)
                              FlSpot(i.toDouble(), points[i].xp.toDouble()),
                          ],
                          color: color,
                          dotData: const FlDotData(show: false),
                          barWidth: 3,
                        ),
                      ],
                      gridData: const FlGridData(show: false),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          Text('AKTIVITAS TERBARU', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            const Text('Belum ada log pada stat ini.')
          else
            for (final log in recent) ...[
              Text(
                '${formatDateId(log.loggedAt)} • '
                '${log.durationMinutes} mnt • '
                '${log.difficulty.name.toUpperCase()} • '
                '+${log.xpEarned} XP',
                style: textTheme.bodySmall,
              ),
              if (log.note != null) ...[
                const SizedBox(height: 2),
                Text(
                  log.note!,
                  style: textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}
