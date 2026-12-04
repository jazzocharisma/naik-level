import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/insight_engine.dart';

void main() {
  group('InsightEngine - 12 Aturan (PRD F12)', () {
    test('Aturan 1: Stat Rapid Growth memicu jika XP naik >= 30%', () {
      const input = InsightInput(
        statXpLastWeek: {StatKey.intelligence: 100},
        statXpThisWeek: {StatKey.intelligence: 140}, // +40%
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_stat_rapid_growth_INT'),
        isTrue,
      );
      expect(insights.first.message, contains('Intelligence naik 40%'));
    });

    test(
        'Aturan 2: Neglected Stat memicu jika minggu lalu aktif tapi minggu ini 0',
        () {
      const input = InsightInput(
        statXpLastWeek: {StatKey.vit: 80},
        statXpThisWeek: {StatKey.vit: 0},
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_stat_neglected_VIT'),
        isTrue,
      );
    });

    test(
        'Aturan 3: Budget Warning memicu jika pengeluaran >= 80% sebelum tgl 20',
        () {
      const input = InsightInput(
        budgetStatuses: [
          InsightBudgetStatus(
            categoryName: 'Jajan',
            spent: 85000,
            limit: 100000, // 85%
            dayOfMonth: 12,
          ),
        ],
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_budget_warning_Jajan'),
        isTrue,
      );
      expect(
          insights.first.message, contains('85% dari budget di tanggal 12'));
    });

    test('Aturan 4: Budget Exceeded memicu jika pengeluaran >= 100%', () {
      const input = InsightInput(
        budgetStatuses: [
          InsightBudgetStatus(
            categoryName: 'Belanja',
            spent: 120000,
            limit: 100000,
            dayOfMonth: 25,
          ),
        ],
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_budget_exceeded_Belanja'),
        isTrue,
      );
    });

    test('Aturan 5: Peak Productivity Day memicu untuk hari tersibuk', () {
      const input = InsightInput(
        dayOfWeekActivityCounts: {
          1: 2,
          2: 5, // Selasa 5 aktivitas
          3: 1,
        },
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_peak_productivity_day'),
        isTrue,
      );
      expect(insights.first.message, contains('Selasa (5 aktivitas)'));
    });

    test('Aturan 6: Streak Milestone memicu pada kelipatan 7 hari', () {
      const input = InsightInput(
        currentStreak: 14,
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_streak_milestone_14'),
        isTrue,
      );
      expect(insights.first.message, contains('Streak 14 hari tercapai'));
    });

    test('Aturan 7: Freeze Available memicu jika freeze > 0 dan streak >= 3',
        () {
      const input = InsightInput(
        currentStreak: 5,
        unusedFreezes: 2,
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_streak_freeze_ready'),
        isTrue,
      );
      expect(insights.first.message, contains('2 Streak Freeze aktif'));
    });

    test(
        'Aturan 8: Great Savings Ratio memicu jika tabungan >= 20% dari pemasukan',
        () {
      const input = InsightInput(
        monthlyIncome: 10000000,
        monthlySavings: 2500000, // 25%
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_savings_milestone'),
        isTrue,
      );
      expect(insights.first.message, contains('25% dari pemasukan'));
    });

    test('Aturan 9: Daily Quests Cleared memicu jika semua quest harian tuntas',
        () {
      const input = InsightInput(
        dailyQuestsTotal: 3,
        dailyQuestsCompleted: 3,
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_daily_quests_cleared'),
        isTrue,
      );
    });

    test(
        'Aturan 10: High Difficulty Dedication memicu jika >= 5 aktivitas hard/normal',
        () {
      const input = InsightInput(
        recentHardLogsCount: 6,
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_high_difficulty_dedication'),
        isTrue,
      );
    });

    test('Aturan 11: Recent Achievement Unlocked memicu notif gelar baru', () {
      const input = InsightInput(
        recentAchievementUnlocked: true,
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_recent_achievement'),
        isTrue,
      );
    });

    test(
        'Aturan 12: Well Rounded Hero memicu jika >= 5 stat aktif minggu ini',
        () {
      const input = InsightInput(
        statXpThisWeek: {
          StatKey.str: 50,
          StatKey.intelligence: 40,
          StatKey.vit: 30,
          StatKey.cha: 20,
          StatKey.dis: 10,
        },
      );
      final insights = InsightEngine.evaluate(input);
      expect(
        insights.any((i) => i.ruleKey == 'rule_well_rounded_hero'),
        isTrue,
      );
    });
  });
}
