import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/recap_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/recap_period.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';

class _FixedClock implements Clock {
  _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  late AppDatabase db;
  late RecapRepository repo;
  final testDate = DateTime(2026, 11, 20, 12, 0);
  final clock = _FixedClock(testDate);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = RecapRepository(db, clock: clock);
  });

  tearDown(() async {
    await db.close();
  });

  group('getRecap', () {
    test('weekly recap menghitung XP dan aktivitas dalam 1 minggu', () async {
      final monday = DateTime(2026, 11, 17); // Senin minggu ini
      final wednesday = DateTime(2026, 11, 19);

      // XP events
      await db.into(db.xpEvents).insert(XpEventsCompanion.insert(
        statKey: StatKey.str.code,
        amount: 50,
        sourceType: XpSourceType.activity.name,
        sourceId: const Value(1),
        occurredOn: localDateKey(monday),
        createdAt: monday,
      ));
      await db.into(db.xpEvents).insert(XpEventsCompanion.insert(
        statKey: StatKey.intelligence.code,
        amount: 30,
        sourceType: XpSourceType.activity.name,
        sourceId: const Value(2),
        occurredOn: localDateKey(wednesday),
        createdAt: wednesday,
      ));

      // Activity logs
      final catId = (await db.select(db.activityCategories).get()).first.id;
      await db.into(db.activityLogs).insert(ActivityLogsCompanion.insert(
        categoryId: catId,
        durationMin: 60,
        difficulty: 'Normal',
        loggedAt: monday,
        createdAt: monday,
      ));
      await db.into(db.activityLogs).insert(ActivityLogsCompanion.insert(
        categoryId: catId,
        durationMin: 45,
        difficulty: 'Normal',
        loggedAt: wednesday,
        createdAt: wednesday,
      ));

      final recap = await repo.getRecap(PeriodType.weekly);

      expect(recap.periodType, PeriodType.weekly);
      expect(recap.totalXpEarned, 80);
      expect(recap.activitiesLogged, 2);
      expect(recap.statProgressionMap[StatKey.str], 50);
      expect(recap.statProgressionMap[StatKey.intelligence], 30);
      expect(recap.topStatKey, StatKey.str);
    });

    test('monthly recap menghitung transaksi finansial', () async {
      final walletId = (await db.select(db.wallets).get()).first.id;
      final categoryId = (await db.select(db.moneyCategories).get()).first.id;

      // Transaksi bulan ini
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
        kind: 'expense',
        amount: 150000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 5),
        createdAt: DateTime(2026, 11, 5),
      ));
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
        kind: 'income',
        amount: 500000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 10),
        createdAt: DateTime(2026, 11, 10),
      ));

      // Transaksi bulan lalu (harus diabaikan)
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
        kind: 'expense',
        amount: 200000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: DateTime(2026, 10, 15),
        createdAt: DateTime(2026, 10, 15),
      ));

      final recap = await repo.getRecap(PeriodType.monthly);

      expect(recap.totalExpense, 150000);
      expect(recap.totalIncome, 500000);
      expect(recap.netBalance, 350000);
    });

    test('allTime recap menghitung semua data sejak awal', () async {
      final jan1 = DateTime(2026, 1, 1);

      // XP dari berbagai waktu
      await db.into(db.xpEvents).insert(XpEventsCompanion.insert(
        statKey: StatKey.vit.code,
        amount: 100,
        sourceType: XpSourceType.activity.name,
        sourceId: const Value(1),
        occurredOn: localDateKey(jan1),
        createdAt: jan1,
      ));
      await db.into(db.xpEvents).insert(XpEventsCompanion.insert(
        statKey: StatKey.vit.code,
        amount: 200,
        sourceType: XpSourceType.activity.name,
        sourceId: const Value(2),
        occurredOn: localDateKey(testDate),
        createdAt: testDate,
      ));

      final recap = await repo.getRecap(PeriodType.allTime);

      expect(recap.totalXpEarned, 300);
      expect(recap.statProgressionMap[StatKey.vit], 300);
    });

    test('recap dengan data kosong mengembalikan nilai 0', () async {
      final recap = await repo.getRecap(PeriodType.weekly);

      expect(recap.totalXpEarned, 0);
      expect(recap.activitiesLogged, 0);
      expect(recap.questsCompleted, 0);
      expect(recap.achievementsUnlocked, 0);
      expect(recap.totalExpense, 0);
      expect(recap.totalIncome, 0);
      expect(recap.topStatKey, isNull);
    });

    test('heatmap daily activity counts dihitung dengan benar', () async {
      final monday = DateTime(2026, 11, 17);
      final tuesday = DateTime(2026, 11, 18);
      final wednesday = DateTime(2026, 11, 19);

      final catId = (await db.select(db.activityCategories).get()).first.id;

      // 3 log pada Senin
      for (int i = 0; i < 3; i++) {
        await db.into(db.activityLogs).insert(ActivityLogsCompanion.insert(
          categoryId: catId,
          durationMin: 30,
          difficulty: 'Normal',
          loggedAt: monday,
          createdAt: monday,
        ));
      }

      // 1 log pada Rabu
      await db.into(db.activityLogs).insert(ActivityLogsCompanion.insert(
        categoryId: catId,
        durationMin: 45,
        difficulty: 'Normal',
        loggedAt: wednesday,
        createdAt: wednesday,
      ));

      final recap = await repo.getRecap(PeriodType.weekly);

      expect(recap.dailyActivityCounts['2026-11-17'], 3);
      expect(recap.dailyActivityCounts['2026-11-18'], isNull); // Selasa kosong
      expect(recap.dailyActivityCounts['2026-11-19'], 1);
    });

    test('timeline milestones berisi achievement dan main quest selesai',
        () async {
      final now = testDate;

      // Tambah achievement unlock
      await db.into(db.achievementUnlocks).insert(
        AchievementUnlocksCompanion.insert(
          achievementId: 'first_step',
          unlockedAt: now,
        ),
      );

      // Tambah main quest selesai
      final catId = (await db.select(db.moneyCategories).get()).first.id;
      await db.into(db.quests).insert(QuestsCompanion.insert(
        title: 'Capai Level 10',
        questType: 'main',
        statKey: 'str',
        rewardXp: 500,
        doneOn: const Value(now),
      ));

      final recap = await repo.getRecap(PeriodType.allTime);

      expect(recap.milestones.length, greaterThanOrEqualTo(1));
      expect(
        recap.milestones.any((m) => m.subtitle.contains('Achievement')),
        isTrue,
      );
    });
  });
}
