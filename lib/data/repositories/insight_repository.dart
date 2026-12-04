import 'package:drift/drift.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/insight_engine.dart';

/// Repository untuk mesin insight otomatis (PRD F12).
class InsightRepository {
  InsightRepository(this._db, {required this.clock});

  final AppDatabase _db;
  final Clock clock;

  /// Evaluasi seluruh aturan dan kembalikan insight yang belum tampil dalam 3 hari.
  Future<List<Insight>> evaluateAndMarkSeen() async {
    final input = await _buildInsightInput();
    final allInsights = InsightEngine.evaluate(input);

    final now = clock.now();
    final threshold = now.subtract(const Duration(days: 3));
    final recentlyShown = await (_db.select(_db.insightsShown)
          ..where((tbl) => tbl.shownAt.isBiggerOrEqualValue(threshold)))
        .get();

    final recentlySeenKeys = <String>{};
    for (final row in recentlyShown) {
      recentlySeenKeys.add(row.ruleKey);
    }

    final newInsights = <Insight>[];
    for (final insight in allInsights) {
      if (!recentlySeenKeys.contains(insight.ruleKey)) {
        newInsights.add(insight);
        await _markAsShown(insight.ruleKey);
      }
    }

    return newInsights;
  }

  Future<InsightInput> _buildInsightInput() async {
    final now = clock.now();
    final statXpThisWeek = await _statXpInWeekRange(
        now.subtract(const Duration(days: 7)), now);
    final statXpLastWeek = await _statXpInWeekRange(
        now.subtract(const Duration(days: 14)),
        now.subtract(const Duration(days: 7)));

    final streakState = await _db.streakState.select().getSingle();
    final currentStreak = streakState.currentDays;
    final unusedFreezes = streakState.unusedFreezes;

    final dayOfWeekActivityCounts = await _countActivityByDayOfWeek(
        now.subtract(const Duration(days: 7)), now);

    final monthlyIncome = await _sumTransactionsInMonth('income');
    final monthlySavings = await _sumSavingsInMonth();
    final budgetStatuses = await _buildBudgetStatuses();

    final recentHardLogsCount = await _countRecentHardLogs(
        now.subtract(const Duration(days: 7)), now);
    final recentAchievementUnlocked = await _checkRecentAchievement(
        now.subtract(const Duration(days: 7)), now);

    return InsightInput(
      statXpThisWeek: statXpThisWeek,
      statXpLastWeek: statXpLastWeek,
      currentStreak: currentStreak,
      unusedFreezes: unusedFreezes,
      dayOfWeekActivityCounts: dayOfWeekActivityCounts,
      budgetStatuses: budgetStatuses,
      monthlyIncome: monthlyIncome,
      monthlySavings: monthlySavings,
      dailyQuestsTotal: 3,
      dailyQuestsCompleted: 3,
      recentHardLogsCount: recentHardLogsCount,
      recentAchievementUnlocked: recentAchievementUnlocked,
    );
  }

  Future<Map<StatKey, int>> _statXpInWeekRange(
      DateTime start, DateTime end) async {
    final result = <StatKey, int>{};
    for (final stat in StatKey.values) {
      final xp = await _xpInPeriod(stat, start, end);
      result[stat] = xp;
    }
    return result;
  }

  Future<int> _xpInPeriod(StatKey stat, DateTime start, DateTime end) async {
    final startKey = localDateKey(start);
    final endKey = localDateKey(end);

    final query = _db.selectOnly(_db.xpEvents)
      ..addColumns([_db.xpEvents.amount.sum()])
      ..where(_db.xpEvents.statKey.equals(stat.code))
      ..where(_db.xpEvents.occurredOn.isBiggerOrEqualValue(startKey))
      ..where(_db.xpEvents.occurredOn.isSmallerOrEqualValue(endKey));

    final result = await query.getSingle();
    return result.read(_db.xpEvents.amount.sum()) ?? 0;
  }

  Future<Map<int, int>> _countActivityByDayOfWeek(
      DateTime start, DateTime end) async {
    final result = <int, int>{};
    for (int i = 1; i <= 7; i++) {
      result[i] = 0;
    }

    for (int i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      final dayEnd = day.add(const Duration(days: 1));
      final count = await (_db.selectOnly(_db.activityLogs)
            ..addColumns([_db.activityLogs.id.count()])
            ..where(_db.activityLogs.loggedAt.isBiggerOrEqualValue(day))
            ..where(_db.activityLogs.loggedAt.isSmallerOrEqualValue(dayEnd)))
          .getSingle();
      final idx = day.weekday;
      result[idx] = count.read(_db.activityLogs.id.count()) ?? 0;
    }
    return result;
  }

  Future<int> _sumTransactionsInMonth(String kind) async {
    final monthStart = DateTime(clock.now().year, clock.now().month, 1);
    final monthEnd = DateTime(clock.now().year, clock.now().month + 1, 1)
        .subtract(const Duration(days: 1));

    final rows = await (_db.select(_db.transactions)
          ..where((t) =>
              t.occurredAt.isBiggerOrEqualValue(monthStart) &
              t.occurredAt.isSmallerOrEqualValue(monthEnd) &
              t.kind.equals(kind)))
        .get();

    var total = 0;
    for (final row in rows) {
      total += row.amount;
    }
    return total;
  }

  Future<int> _sumSavingsInMonth() async {
    final monthStart = DateTime(clock.now().year, clock.now().month, 1);
    final monthEnd = DateTime(clock.now().year, clock.now().month + 1, 1)
        .subtract(const Duration(days: 1));

    final rows = await (_db.selectOnly(_db.xpEvents)
          ..addColumns([_db.xpEvents.amount.sum()])
          ..where(_db.xpEvents.sourceType.equals('finance_savings'))
          ..where(_db.xpEvents.occurredOn
              .isBiggerOrEqualValue(localDateKey(monthStart)))
          ..where(_db.xpEvents.occurredOn
              .isSmallerOrEqualValue(localDateKey(monthEnd))))
        .get();

    return rows.fold<int>(0, (sum, row) => sum + (row.read(_db.xpEvents.amount.sum()) ?? 0));
  }

  Future<List<InsightBudgetStatus>> _buildBudgetStatuses() async {
    final monthStart = DateTime(clock.now().year, clock.now().month, 1);
    final monthEnd = DateTime(clock.now().year, clock.now().month + 1, 1)
        .subtract(const Duration(days: 1));
    final monthStr =
        '${clock.now().year}-${clock.now().month.toString().padLeft(2, '0')}';

    final rows = await (_db.select(_db.budgets)
          ..where((b) => b.month.equals(monthStr)))
        .get();

    final statuses = <InsightBudgetStatus>[];
    for (final row in rows) {
      final catId = row.categoryId;
      final category = await (_db.select(_db.moneyCategories)
            ..where((c) => c.id.equals(catId)))
          .getSingle();

      final expenseRows = await (_db.select(_db.transactions)
            ..where((t) =>
                t.categoryId.equals(catId) &
                t.kind.equals('expense') &
                t.occurredAt.isBiggerOrEqualValue(monthStart) &
                t.occurredAt.isSmallerOrEqualValue(monthEnd)))
          .get();

      final spent = expenseRows.fold(0, (s, r) => s + r.amount);
      final limit = row.limitAmount;
      final dayOfMonth = clock.now().day;

      statuses.add(InsightBudgetStatus(
        categoryName: category.name,
        spent: spent,
        limit: limit,
        dayOfMonth: dayOfMonth,
      ));
    }
    return statuses;
  }

  Future<int> _countRecentHardLogs(DateTime start, DateTime end) async {
    final count = await (_db.selectOnly(_db.activityLogs)
            ..addColumns([_db.activityLogs.id.count()])
            ..where(_db.activityLogs.loggedAt.isBiggerOrEqualValue(start))
            ..where(_db.activityLogs.loggedAt.isSmallerOrEqualValue(end))
            ..where(_db.activityLogs.difficulty.isIn(['Normal', 'Hard'])))
        .getSingle();
    return count.read(_db.activityLogs.id.count()) ?? 0;
  }

  Future<bool> _checkRecentAchievement(DateTime start, DateTime end) async {
    final count = await (_db.selectOnly(_db.achievementUnlocks)
            ..addColumns([_db.achievementUnlocks.achievementId.count()])
            ..where(_db.achievementUnlocks.unlockedAt.isBiggerOrEqualValue(start))
            ..where(_db.achievementUnlocks.unlockedAt.isSmallerOrEqualValue(end)))
        .getSingle();
    return (count.read(_db.achievementUnlocks.achievementId.count()) ?? 0) > 0;
  }

  Future<void> _markAsShown(String ruleKey) async {
    final now = clock.now();
    await _db.into(_db.insightsShown).insertOnConflictUpdate(
          InsightsShownCompanion.insert(
            ruleKey: ruleKey,
            shownAt: now,
          ),
        );
  }
}
