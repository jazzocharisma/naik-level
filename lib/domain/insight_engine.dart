import 'package:naik_level/domain/entities/stat_key.dart';

/// Model hasil insight (PRD F12).
class Insight {
  const Insight({
    required this.ruleKey,
    required this.message,
    required this.category,
    this.statKey,
  });

  final String ruleKey;
  final String message;
  final InsightCategory category;
  final StatKey? statKey;

  @override
  String toString() => 'Insight($ruleKey: $message)';
}

enum InsightCategory {
  statGrowth,
  statWarning,
  budget,
  productivity,
  streak,
  quest,
  achievement,
}

/// Status budget kategori untuk evaluasi insight.
class InsightBudgetStatus {
  const InsightBudgetStatus({
    required this.categoryName,
    required this.spent,
    required this.limit,
    required this.dayOfMonth,
  });

  final String categoryName;
  final int spent;
  final int limit;
  final int dayOfMonth;

  double get ratio => limit > 0 ? spent / limit : 0.0;
}

/// Input data murni untuk dievaluasi oleh InsightEngine.
class InsightInput {
  const InsightInput({
    this.statXpThisWeek = const {},
    this.statXpLastWeek = const {},
    this.currentStreak = 0,
    this.unusedFreezes = 0,
    this.dayOfWeekActivityCounts = const {},
    this.budgetStatuses = const [],
    this.monthlyIncome = 0,
    this.monthlySavings = 0,
    this.dailyQuestsTotal = 0,
    this.dailyQuestsCompleted = 0,
    this.recentHardLogsCount = 0,
    this.recentAchievementUnlocked = false,
  });

  final Map<StatKey, int> statXpThisWeek;
  final Map<StatKey, int> statXpLastWeek;
  final int currentStreak;
  final int unusedFreezes;
  /// 1 = Senin, 7 = Minggu -> jumlah log aktivitas
  final Map<int, int> dayOfWeekActivityCounts;
  final List<InsightBudgetStatus> budgetStatuses;
  final int monthlyIncome;
  final int monthlySavings;
  final int dailyQuestsTotal;
  final int dailyQuestsCompleted;
  final int recentHardLogsCount;
  final bool recentAchievementUnlocked;
}

/// Mesin penghasil insight otomatis berbasis 12 aturan (PRD F12).
class InsightEngine {
  const InsightEngine._();

  static const List<String> dayNames = [
    '',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Evaluasi seluruh aturan dan kembalikan daftar insight yang relevan.
  static List<Insight> evaluate(InsightInput input) {
    final insights = <Insight>[];

    // Aturan 1: Stat Rapid Growth (XP stat naik >= 30% dibanding minggu lalu)
    for (final stat in StatKey.values) {
      final thisWeek = input.statXpThisWeek[stat] ?? 0;
      final lastWeek = input.statXpLastWeek[stat] ?? 0;
      if (lastWeek > 0 && thisWeek >= (lastWeek * 1.3).round()) {
        final pct = (((thisWeek - lastWeek) / lastWeek) * 100).round();
        insights.add(Insight(
          ruleKey: 'rule_stat_rapid_growth_${stat.code}',
          message: '${stat.label} naik $pct% dibanding minggu lalu. Laju perkembangan sangat bagus!',
          category: InsightCategory.statGrowth,
          statKey: stat,
        ));
      }
    }

    // Aturan 2: Neglected Stat (Stat 0 XP minggu ini padahal minggu lalu aktif)
    for (final stat in StatKey.values) {
      final thisWeek = input.statXpThisWeek[stat] ?? 0;
      final lastWeek = input.statXpLastWeek[stat] ?? 0;
      if (lastWeek > 0 && thisWeek == 0) {
        insights.add(Insight(
          ruleKey: 'rule_stat_neglected_${stat.code}',
          message: 'Belum ada aktivitas ${stat.label} minggu ini. Sempatkan sesi ringan untuk menjaga keseimbangan!',
          category: InsightCategory.statWarning,
          statKey: stat,
        ));
      }
    }

    // Aturan 3: Budget Overuse Warning (pengeluaran >= 80% dari budget sebelum tanggal 20)
    for (final budget in input.budgetStatuses) {
      if (budget.dayOfMonth <= 20 && budget.ratio >= 0.8 && budget.ratio < 1.0) {
        final pct = (budget.ratio * 100).round();
        insights.add(Insight(
          ruleKey: 'rule_budget_warning_${budget.categoryName}',
          message: 'Pengeluaran "${budget.categoryName}" sudah $pct% dari budget di tanggal ${budget.dayOfMonth}. Waktunya berhemat!',
          category: InsightCategory.budget,
        ));
      }
    }

    // Aturan 4: Budget Exceeded (pengeluaran >= 100% dari limit)
    for (final budget in input.budgetStatuses) {
      if (budget.ratio >= 1.0) {
        insights.add(Insight(
          ruleKey: 'rule_budget_exceeded_${budget.categoryName}',
          message: 'Budget "${budget.categoryName}" sudah terlampaui. Kendalikan pengeluaran kategori ini hingga akhir bulan.',
          category: InsightCategory.budget,
        ));
      }
    }

    // Aturan 5: Peak Productivity Day (Hari dengan aktivitas terbanyak)
    if (input.dayOfWeekActivityCounts.isNotEmpty) {
      var peakDay = 1;
      var maxCount = 0;
      for (final entry in input.dayOfWeekActivityCounts.entries) {
        if (entry.value > maxCount) {
          maxCount = entry.value;
          peakDay = entry.key;
        }
      }
      if (maxCount >= 3 && peakDay >= 1 && peakDay <= 7) {
        insights.add(Insight(
          ruleKey: 'rule_peak_productivity_day',
          message: 'Kamu paling produktif di hari ${dayNames[peakDay]} ($maxCount aktivitas). Pertahankan ritme ini!',
          category: InsightCategory.productivity,
        ));
      }
    }

    // Aturan 6: Streak Milestone (7, 14, 30, dsb)
    if (input.currentStreak > 0 && input.currentStreak % 7 == 0) {
      insights.add(Insight(
        ruleKey: 'rule_streak_milestone_${input.currentStreak}',
        message: 'Streak ${input.currentStreak} hari tercapai! Pertahankan momentum dengan quest harianmu.',
        category: InsightCategory.streak,
      ));
    }

    // Aturan 7: Freeze Streak Available (punya freeze cadangan)
    if (input.unusedFreezes > 0 && input.currentStreak >= 3) {
      insights.add(Insight(
        ruleKey: 'rule_streak_freeze_ready',
        message: 'Kamu memiliki ${input.unusedFreezes} Streak Freeze aktif. Jangan takut rehat jika dibutuhkan.',
        category: InsightCategory.streak,
      ));
    }

    // Aturan 8: Great Savings Ratio (Tabungan >= 20% dari total pemasukan)
    if (input.monthlyIncome > 0 && input.monthlySavings >= (input.monthlyIncome * 0.2)) {
      final pct = ((input.monthlySavings / input.monthlyIncome) * 100).round();
      insights.add(Insight(
        ruleKey: 'rule_savings_milestone',
        message: 'Tabungan bulan ini mencapai $pct% dari pemasukan. Pertumbuhan Wealth luar biasa!',
        category: InsightCategory.budget,
      ));
    }

    // Aturan 9: Daily Quests Cleared (Semua daily quest selesai)
    if (input.dailyQuestsTotal > 0 && input.dailyQuestsCompleted == input.dailyQuestsTotal) {
      insights.add(const Insight(
        ruleKey: 'rule_daily_quests_cleared',
        message: 'Kamu telah menyelesaikan semua daily quest hari ini! Istirahatlah, pahlawan.',
        category: InsightCategory.quest,
      ));
    }

    // Aturan 10: High Difficulty Dedication (Banyak log Normal/Hard tercatat)
    if (input.recentHardLogsCount >= 5) {
      insights.add(Insight(
        ruleKey: 'rule_high_difficulty_dedication',
        message: 'Dedikasi tinggi! ${input.recentHardLogsCount} aktivitas berintensitas tinggi diselesaikan baru-baru ini.',
        category: InsightCategory.productivity,
      ));
    }

    // Aturan 11: Recent Achievement Unlocked
    if (input.recentAchievementUnlocked) {
      insights.add(const Insight(
        ruleKey: 'rule_recent_achievement',
        message: 'Pencapaian baru terbuka! Cek menu Achievement untuk mengklaim gelarmu.',
        category: InsightCategory.achievement,
      ));
    }

    // Aturan 12: General Encouragement / Balance (Semua stat mendapat XP minggu ini)
    final activeStats = input.statXpThisWeek.entries.where((e) => e.value > 0).length;
    if (activeStats >= 5) {
      insights.add(const Insight(
        ruleKey: 'rule_well_rounded_hero',
        message: 'Karaktermu sangat seimbang minggu ini dengan pertumbuhan merata di hampir semua stat!',
        category: InsightCategory.statGrowth,
      ));
    }

    return insights;
  }
}
