import 'package:drift/drift.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/achievement_engine.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/recap_period.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

/// Agregasi data untuk rekap mingguan, bulanan, all-time (PRD F10).
class RecapRepository {
  RecapRepository(this._db, {required this.clock});

  final AppDatabase _db;
  final Clock clock;

  /// Dapatkan recap untuk periode tertentu.
  Future<RecapPeriod> getRecap(PeriodType periodType) async {
    final now = clock.now();
    final (startDate, endDate) = _getPeriodBounds(periodType, now);

    // XP earned dalam periode (dari ledger xp_events)
    final statXpMap = <StatKey, int>{};
    for (final stat in StatKey.values) {
      final xp = await _xpInPeriod(stat, startDate, endDate);
      statXpMap[stat] = xp;
    }
    final totalXp = statXpMap.values.fold(0, (sum, xp) => sum + xp);
    final topStat = statXpMap.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    // Aktivitas logged
    final activityCount = await _countActivityLogs(startDate, endDate);

    // Quest completed
    final questCount = await _countQuestsCompleted(startDate, endDate);

    // Achievement unlocked
    final achievementCount = await _countAchievementsUnlocked(startDate, endDate);

    // Transaksi finansial
    final (totalExpense, totalIncome) = await _getFinancialSummary(startDate, endDate);

    // Heatmap data
    final dailyActivityCounts = await _getDailyActivityCounts(startDate, endDate);

    // Timeline milestone
    final milestones = await _getMilestones(startDate, endDate);

    return RecapPeriod(
      periodType: periodType,
      startDate: startDate,
      endDate: endDate,
      totalXpEarned: totalXp,
      activitiesLogged: activityCount,
      questsCompleted: questCount,
      achievementsUnlocked: achievementCount,
      statProgressionMap: statXpMap,
      topStatKey: totalXp > 0 ? topStat : null,
      totalExpense: totalExpense,
      totalIncome: totalIncome,
      dailyActivityCounts: dailyActivityCounts,
      milestones: milestones,
    );
  }

  /// Tentukan batas awal dan akhir periode berdasarkan tipe.
  (DateTime, DateTime) _getPeriodBounds(PeriodType type, DateTime now) {
    return switch (type) {
      PeriodType.weekly => (
          startOfLocalDay(now.subtract(Duration(days: now.weekday - 1))),
          endOfLocalDay(now),
        ),
      PeriodType.monthly => (
          DateTime(now.year, now.month, 1),
          endOfLocalDay(DateTime(now.year, now.month + 1, 0)),
        ),
      PeriodType.allTime => (
          DateTime(2020, 1, 1), // arbitrary far past
          endOfLocalDay(now),
        ),
    };
  }

  /// Total XP dari satu stat dalam periode.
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

  /// Jumlah activity logs dalam periode.
  Future<int> _countActivityLogs(DateTime start, DateTime end) async {
    final count = await (_db.selectOnly(_db.activityLogs)
          ..addColumns([_db.activityLogs.id.count()])
          ..where(_db.activityLogs.loggedAt.isBiggerOrEqualValue(start))
          ..where(_db.activityLogs.loggedAt.isSmallerOrEqualValue(end)))
        .getSingle();
    return count.read(_db.activityLogs.id.count()) ?? 0;
  }

  /// Jumlah quest selesai dalam periode (doneOn != null).
  Future<int> _countQuestsCompleted(DateTime start, DateTime end) async {
    final count = await (_db.selectOnly(_db.quests)
          ..addColumns([_db.quests.id.count()])
          ..where(_db.quests.doneOn.isBiggerOrEqualValue(start))
          ..where(_db.quests.doneOn.isSmallerOrEqualValue(end)))
        .getSingle();
    return count.read(_db.quests.id.count()) ?? 0;
  }

  /// Jumlah achievement terbuka dalam periode.
  Future<int> _countAchievementsUnlocked(DateTime start, DateTime end) async {
    final count = await (_db.selectOnly(_db.achievementUnlocks)
          ..addColumns([_db.achievementUnlocks.achievementId.count()])
          ..where(_db.achievementUnlocks.unlockedAt.isBiggerOrEqualValue(start))
          ..where(_db.achievementUnlocks.unlockedAt.isSmallerOrEqualValue(end)))
        .getSingle();
    return count.read(_db.achievementUnlocks.achievementId.count()) ?? 0;
  }

  /// Total pemasukan dan pengeluaran dalam periode.
  Future<(int, int)> _getFinancialSummary(DateTime start, DateTime end) async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) =>
              t.occurredAt.isBiggerOrEqualValue(start) &
              t.occurredAt.isSmallerOrEqualValue(end)))
        .get();

    var expense = 0;
    var income = 0;
    for (final row in rows) {
      if (row.kind == 'expense') {
        expense += row.amount;
      } else if (row.kind == 'income') {
        income += row.amount;
      }
    }
    return (expense, income);
  }

  /// Peta tanggal (yyyy-MM-dd) -> jumlah log aktivitas dalam periode.
  Future<Map<String, int>> _getDailyActivityCounts(
      DateTime start, DateTime end) async {
    final rows = await (_db.selectOnly(_db.activityLogs)
          ..addColumns([_db.activityLogs.loggedAt])
          ..where(_db.activityLogs.loggedAt.isBiggerOrEqualValue(start))
          ..where(_db.activityLogs.loggedAt.isSmallerOrEqualValue(end)))
        .get();

    final counts = <String, int>{};
    for (final row in rows) {
      final loggedAt = row.read(_db.activityLogs.loggedAt);
      if (loggedAt != null) {
        final key = localDateKey(loggedAt);
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Linimasa milestone penting (achievement terbuka & main quest selesai).
  Future<List<TimelineMilestone>> _getMilestones(
      DateTime start, DateTime end) async {
    final milestones = <TimelineMilestone>[];

    // 1. Achievement unlocks
    final unlocks = await (_db.select(_db.achievementUnlocks)
          ..where((a) =>
              a.unlockedAt.isBiggerOrEqualValue(start) &
              a.unlockedAt.isSmallerOrEqualValue(end)))
        .get();

    final allAchievements = {
      for (final a in const AchievementEngine().allAchievements) a.id: a.name
    };

    for (final unlock in unlocks) {
      final name =
          allAchievements[unlock.achievementId] ?? unlock.achievementId;
      milestones.add(TimelineMilestone(
        title: name,
        subtitle: 'Achievement Terbuka',
        occurredAt: unlock.unlockedAt,
        iconCode: 'trophy',
      ));
    }

    // 2. Main quests selesai
    final mainQuests = await (_db.select(_db.quests)
          ..where((q) =>
              q.questType.equals('main') &
              q.doneOn.isBiggerOrEqualValue(start) &
              q.doneOn.isSmallerOrEqualValue(end)))
        .get();

    for (final q in mainQuests) {
      if (q.doneOn != null) {
        milestones.add(TimelineMilestone(
          title: q.title,
          subtitle: 'Quest Utama Selesai',
          occurredAt: q.doneOn!,
          iconCode: 'quest',
        ));
      }
    }

    // Urutkan dari yang paling baru
    milestones.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return milestones;
  }
}
