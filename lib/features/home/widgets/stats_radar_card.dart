import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';

/// Radar chart hexagon 6 stat (PRD F2-AC3).
///
/// Nilai yang diplot adalah level tiap stat agar perbandingan antar-stat adil
/// meski total XP berbeda-beda. Membuka halaman detail (PRD F3-AC2).
class StatsRadarCard extends StatelessWidget {
  const StatsRadarCard({required this.stats, super.key});

  final List<StatProgress> stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PixelPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('RADAR STAT', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          InkWell(
            onTap: () =>
                context.push(AppRoutes.stat, extra: stats.first.statKey),
            child: SizedBox(
              height: 260,
              child: RadarChart(
                RadarChartData(
                  dataSets: [
                    RadarDataSet(
                      dataEntries: [
                        for (final stat in stats)
                          RadarEntry(value: stat.level.toDouble()),
                      ],
                      fillColor: PixelColors.gold.withValues(alpha: 0.20),
                      borderColor: PixelColors.gold,
                      borderWidth: 2,
                      entryRadius: 3,
                    ),
                  ],
                  radarShape: RadarShape.polygon,
                  radarBackgroundColor: PixelColors.background,
                  radarBorderData: const BorderSide(
                    color: PixelColors.border,
                    width: 2,
                  ),
                  gridBorderData: const BorderSide(
                    color: PixelColors.surface,
                    width: 2,
                  ),
                  tickBorderData: const BorderSide(
                    color: PixelColors.surface,
                    width: 1,
                  ),
                  tickCount: 3,
                  // Label angka tick tidak penting untuk 6 level yang masih kecil.
                  ticksTextStyle: const TextStyle(
                    fontSize: 0,
                    color: Colors.transparent,
                  ),
                  getTitle: (index, angle) {
                    final key = StatKey.values[index];
                    return RadarChartTitle(text: key.code, angle: 0);
                  },
                  titleTextStyle: const TextStyle(
                    fontFamily: PixelFonts.heading,
                    fontSize: 9,
                    color: PixelColors.textPrimary,
                  ),
                  titlePositionPercentageOffset: 0.10,
                  radarTouchData: RadarTouchData(enabled: false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
