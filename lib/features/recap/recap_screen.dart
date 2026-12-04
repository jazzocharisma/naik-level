import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/utils/currency_formatter.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/entities/recap_period.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/features/insights/insight_providers.dart';
import 'package:naik_level/features/insights/widgets/insight_card.dart';
import 'package:naik_level/features/recap/recap_providers.dart';

/// Layar rekap perjalanan (PRD F10).
class RecapScreen extends ConsumerWidget {
  const RecapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(selectedPeriodProvider);
    final recapAsync = ref.watch(recapDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekap Perjalanan'),
        centerTitle: true,
        actions: [
          recapAsync.maybeWhen(
            data: (recap) => IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Bagikan Recap Card',
              onPressed: () => _showRecapCardDialog(context, recap),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab bar untuk periode
          Container(
            color: PixelColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: _PeriodTab(
                    label: 'Mingguan',
                    isSelected: selectedPeriod == PeriodType.weekly,
                    onTap: () => ref
                        .read(selectedPeriodProvider.notifier)
                        .setPeriod(PeriodType.weekly),
                  ),
                ),
                Expanded(
                  child: _PeriodTab(
                    label: 'Bulanan',
                    isSelected: selectedPeriod == PeriodType.monthly,
                    onTap: () => ref
                        .read(selectedPeriodProvider.notifier)
                        .setPeriod(PeriodType.monthly),
                  ),
                ),
                Expanded(
                  child: _PeriodTab(
                    label: 'All-Time',
                    isSelected: selectedPeriod == PeriodType.allTime,
                    onTap: () => ref
                        .read(selectedPeriodProvider.notifier)
                        .setPeriod(PeriodType.allTime),
                  ),
                ),
              ],
            ),
          ),
          // Content area
          Expanded(
            child: recapAsync.when(
              data: (recap) => _RecapContent(recap: recap),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  const _PeriodTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? PixelColors.gold : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? PixelColors.gold : PixelColors.textMuted,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _RecapContent extends ConsumerWidget {
  const _RecapContent({required this.recap});

  final RecapPeriod recap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(activeInsightsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header periode
          Text(
            recap.periodLabel,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: PixelColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Insight Otomatis (F12)
          insightsAsync.when(
            data: (insights) {
              if (insights.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: insights
                      .take(3)
                      .map((i) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InsightCard(insight: i),
                          ))
                      .toList(),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 4),

          // Total XP Earned
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total XP Diperoleh',
                  style: TextStyle(
                    fontSize: 14,
                    color: PixelColors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${recap.totalXpEarned} XP',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stat Progression
          if (recap.topStatKey != null) ...[
            PixelPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Stat Paling Berkembang',
                    style: TextStyle(
                      fontSize: 14,
                      color: PixelColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color:
                              colorForStat(recap.topStatKey!).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            recap.topStatKey!.code,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorForStat(recap.topStatKey!),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recap.topStatKey!.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: PixelColors.textPrimary,
                              ),
                            ),
                            Text(
                              '+${recap.statProgressionMap[recap.topStatKey!] ?? 0} XP periode ini',
                              style: const TextStyle(
                                fontSize: 12,
                                color: PixelColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Activity & Quest Summary
          Row(
            children: [
              Expanded(
                child: PixelPanel(
                  child: Column(
                    children: [
                      Text(
                        '${recap.activitiesLogged}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: PixelColors.gold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Aktivitas',
                        style: TextStyle(
                          fontSize: 12,
                          color: PixelColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PixelPanel(
                  child: Column(
                    children: [
                      Text(
                        '${recap.questsCompleted}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: PixelColors.gold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Quest Selesai',
                        style: TextStyle(
                          fontSize: 12,
                          color: PixelColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Achievements Unlocked
          PixelPanel(
            child: Row(
              children: [
                const Icon(Icons.emoji_events,
                    color: PixelColors.gold, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${recap.achievementsUnlocked} Achievement Terbuka',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: PixelColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'Pencapaian baru selama periode ini',
                        style: TextStyle(
                          fontSize: 12,
                          color: PixelColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Financial Summary
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rangkuman Finansial',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _FinancialRow(
                  label: 'Pemasukan',
                  amount: recap.totalIncome,
                  color: PixelColors.green,
                ),
                const SizedBox(height: 8),
                _FinancialRow(
                  label: 'Pengeluaran',
                  amount: recap.totalExpense,
                  color: PixelColors.red,
                ),
                const Divider(height: 24),
                _FinancialRow(
                  label: 'Saldo Bersih',
                  amount: recap.netBalance,
                  color: recap.netBalance >= 0
                      ? PixelColors.green
                      : PixelColors.red,
                  isBold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Heatmap Aktivitas (F10-AC2)
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Heatmap Aktivitas',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _ActivityHeatmap(recap: recap),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Linimasa Milestone (F10-AC4)
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Linimasa',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                if (recap.milestones.isEmpty)
                  const Text(
                    'Belum ada milestone pada periode ini.',
                    style: TextStyle(color: PixelColors.textMuted),
                  )
                else
                  ...recap.milestones.map(
                    (m) => _MilestoneTile(milestone: m),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // All Stats Breakdown
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pertumbuhan Semua Stat',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...StatKey.values.map((stat) {
                  final xp = recap.statProgressionMap[stat] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: colorForStat(stat).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              stat.code,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: colorForStat(stat),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            stat.label,
                            style: const TextStyle(
                              color: PixelColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '+$xp XP',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: xp > 0
                                ? PixelColors.gold
                                : PixelColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Heatmap aktivitas ala GitHub.
class _ActivityHeatmap extends StatelessWidget {
  const _ActivityHeatmap({required this.recap});

  final RecapPeriod recap;

  @override
  Widget build(BuildContext context) {
    final counts = recap.dailyActivityCounts;
    if (counts.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada aktivitas dicatat.',
          style: TextStyle(color: PixelColors.textMuted),
        ),
      );
    }

    // 12 minggu terakhir dimulai dari hari Senin.
    final now = DateTime.now();
    final currentMonday = startOfLocalDay(
      now.subtract(Duration(days: now.weekday - 1)),
    );
    final startDate = currentMonday.subtract(const Duration(days: 77));
    const weekCount = 12;

    // Kumpulkan data per hari (baris = hari dalam minggu).
    final dayData = List.generate(weekCount * 7, (index) {
      final day = startDate.add(Duration(days: index));
      final key = localDateKey(day);
      return counts[key] ?? 0;
    });

    // Cari max activity untuk skala warna.
    final maxCount =
        dayData.fold(0, (max, count) => count > max ? count : max);
    if (maxCount == 0) {
      return const Center(
        child: Text(
          'Belum ada aktivitas dicatat.',
          style: TextStyle(color: PixelColors.textMuted),
        ),
      );
    }

    const colorStops = [
      Color(0xFF1E5E3A),
      PixelColors.green,
      PixelColors.gold,
    ];

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Y axis: hari dalam minggu
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['M', 'S', 'R', 'K', 'J', 'S', 'M']
                  .map((day) => Text(day, style: const TextStyle(fontSize: 10)))
                  .toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: weekCount,
                childAspectRatio: 1,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              itemCount: dayData.length,
              itemBuilder: (context, index) {
                final count = dayData[index];
                final colorIndex = (count / maxCount * 3).clamp(0, 3).floor();
                return Container(
                  decoration: BoxDecoration(
                    color: count > 0
                        ? colorStops[colorIndex]
                        : PixelColors.surface,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(
                      color: PixelColors.border,
                      width: 0.5,
                    ),
                  ),
                  child: Tooltip(
                    message: count == 0
                        ? 'Tidak ada aktivitas'
                        : '$count aktivitas',
                    child: const SizedBox.expand(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Tile mil linimasa individual di layar Recap.
class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({required this.milestone});

  final TimelineMilestone milestone;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: PixelColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: PixelColors.border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: PixelColors.gold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                milestone.iconCode,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                Text(
                  milestone.subtitle,
                  style: const TextStyle(
                    color: PixelColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 12, color: PixelColors.textMuted),
        ],
      ),
    );
  }
}

class _FinancialRow extends StatelessWidget {
  const _FinancialRow({
    required this.label,
    required this.amount,
    required this.color,
    this.isBold = false,
  });

  final String label;
  final int amount;
  final Color color;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: PixelColors.textMuted,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          CurrencyFormatter.format(amount),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: isBold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}

void _showRecapCardDialog(BuildContext context, RecapPeriod recap) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: _RecapCardModal(recap: recap),
    ),
  );
}

/// Modal pratinjau Recap Card bergaya pixel untuk dibagikan (PRD F10-AC5).
class _RecapCardModal extends StatelessWidget {
  const _RecapCardModal({required this.recap});

  final RecapPeriod recap;

  String _generateShareText() {
    final topStatStr = recap.topStatKey != null
        ? '${recap.topStatKey!.label} (+${recap.statProgressionMap[recap.topStatKey!] ?? 0} XP)'
        : '-';
    return '''⚔️ Naik Level — ${recap.periodLabel}
✨ Total XP: +${recap.totalXpEarned} XP
🔥 Aktivitas: ${recap.activitiesLogged} log
🎯 Quest Selesai: ${recap.questsCompleted}
🏆 Stat Utama: $topStatStr
💰 Saldo Bersih: ${CurrencyFormatter.format(recap.netBalance)}

#NaikLevel #RealLifeRPG''';
  }

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'RECAP CARD',
                style: TextStyle(
                  fontFamily: 'PressStart2P',
                  fontSize: 14,
                  color: PixelColors.gold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: PixelColors.textMuted),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PixelColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: PixelColors.gold, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    recap.periodLabel.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'PressStart2P',
                      fontSize: 10,
                      color: PixelColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total XP', style: TextStyle(color: PixelColors.textMuted)),
                    Text(
                      '+${recap.totalXpEarned} XP',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: PixelColors.gold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Aktivitas', style: TextStyle(color: PixelColors.textMuted)),
                    Text(
                      '${recap.activitiesLogged}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Quest Tuntas', style: TextStyle(color: PixelColors.textMuted)),
                    Text(
                      '${recap.questsCompleted}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (recap.topStatKey != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Top Stat', style: TextStyle(color: PixelColors.textMuted)),
                      Text(
                        recap.topStatKey!.code,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorForStat(recap.topStatKey!),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tabungan/Net', style: TextStyle(color: PixelColors.textMuted)),
                    Text(
                      CurrencyFormatter.format(recap.netBalance),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: recap.netBalance >= 0 ? PixelColors.green : PixelColors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: PixelColors.gold,
              foregroundColor: PixelColors.border,
            ),
            icon: const Icon(Icons.copy),
            label: const Text('SALIN TEKS RECAP'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _generateShareText()));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Teks Recap disalin ke clipboard!')),
                );
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
