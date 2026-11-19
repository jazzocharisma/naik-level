import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';

class _FixedClock implements Clock {
  _FixedClock(this._current);

  DateTime _current;

  set current(DateTime value) => _current = value;

  @override
  DateTime now() => _current;
}

void main() {
  late AppDatabase db;
  late _FixedClock clock;
  late XpRepository repo;

  final today = DateTime(2026, 10, 6, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = _FixedClock(today);
    repo = XpRepository(db, clock: clock);
  });

  tearDown(() async {
    await db.close();
  });

  StatProgress statOf(List<StatProgress> stats, StatKey key) =>
      stats.singleWhere((s) => s.statKey == key);

  group('award', () {
    test('menulis satu baris ledger dan memperbarui cache', () async {
      final result = await repo.award(
        stat: StatKey.str,
        amount: 60,
        sourceType: XpSourceType.activity,
        sourceId: 1,
      );

      expect(result.statKey, StatKey.str);
      expect(result.totalXp, 60);
      expect(result.level, 1);

      final events = await db.select(db.xpEvents).get();
      expect(events, hasLength(1));
      expect(events.single.statKey, 'STR');
      expect(events.single.amount, 60);
      expect(events.single.sourceType, 'activity');
      expect(events.single.sourceId, 1);
      expect(events.single.occurredOn, '2026-10-06');
      // Drift menyimpan waktu sebagai epoch; saat dibaca kembali nilainya
      // adalah representasi lokal dari instan UTC yang sama.
      expect(events.single.createdAt.isAtSameMomentAs(clock.now()), isTrue);

      final row = await (db.select(
        db.stats,
      )..where((t) => t.statKey.equals('STR'))).getSingle();
      expect(row.totalXp, 60);
      expect(row.level, 1);
    });

    test('cache level mengikuti kurva level', () async {
      await repo.award(
        stat: StatKey.str,
        amount: 100,
        sourceType: XpSourceType.activity,
      );
      expect(statOf(await repo.getStats(), StatKey.str).level, 2);

      await repo.award(
        stat: StatKey.str,
        amount: 200,
        sourceType: XpSourceType.activity,
      );
      final after = statOf(await repo.getStats(), StatKey.str);
      expect(after.totalXp, 300);
      expect(after.level, 3);
    });

    test('satu pemberian besar bisa melompati beberapa level', () async {
      final result = await repo.award(
        stat: StatKey.intelligence,
        amount: 650,
        sourceType: XpSourceType.activity,
      );
      expect(result.level, 4);
    });

    test('stat lain tidak terpengaruh', () async {
      await repo.award(
        stat: StatKey.str,
        amount: 40,
        sourceType: XpSourceType.activity,
      );
      await repo.award(
        stat: StatKey.vit,
        amount: 10,
        sourceType: XpSourceType.activity,
      );

      final stats = await repo.getStats();
      expect(statOf(stats, StatKey.str).totalXp, 40);
      expect(statOf(stats, StatKey.vit).totalXp, 10);
      expect(statOf(stats, StatKey.cha).totalXp, 0);
    });

    test('occurredAt menentukan tanggal lokal, bukan createdAt', () async {
      await repo.award(
        stat: StatKey.dis,
        amount: 10,
        sourceType: XpSourceType.streak,
        occurredAt: DateTime(2026, 10, 3, 23, 30),
      );

      final event = (await db.select(db.xpEvents).get()).single;
      expect(event.occurredOn, '2026-10-03');
      expect(event.createdAt.isAtSameMomentAs(clock.now()), isTrue);
    });

    test('amount <= 0 ditolak dan tidak menulis ledger', () async {
      await expectLater(
        repo.award(
          stat: StatKey.str,
          amount: 0,
          sourceType: XpSourceType.activity,
        ),
        throwsArgumentError,
      );
      await expectLater(
        repo.award(
          stat: StatKey.str,
          amount: -5,
          sourceType: XpSourceType.activity,
        ),
        throwsArgumentError,
      );

      expect(await db.select(db.xpEvents).get(), isEmpty);
      expect(statOf(await repo.getStats(), StatKey.str).totalXp, 0);
    });

    test('mengembalikan progress di dalam level', () async {
      final result = await repo.award(
        stat: StatKey.cha,
        amount: 150,
        sourceType: XpSourceType.activity,
      );

      expect(result.level, 2);
      expect(result.xpIntoLevel, 50);
      expect(result.xpNeededForNext, 200);
      expect(result.fraction, closeTo(0.25, 1e-9));
    });
  });

  group('query XP per hari', () {
    test('xpEarnedOn hanya menjumlah stat dan tanggal yang diminta', () async {
      await repo.award(
        stat: StatKey.str,
        amount: 50,
        sourceType: XpSourceType.activity,
      );
      await repo.award(
        stat: StatKey.str,
        amount: 30,
        sourceType: XpSourceType.activity,
      );
      await repo.award(
        stat: StatKey.str,
        amount: 20,
        sourceType: XpSourceType.activity,
        occurredAt: DateTime(2026, 10, 5, 20),
      );
      await repo.award(
        stat: StatKey.vit,
        amount: 99,
        sourceType: XpSourceType.activity,
      );

      expect(await repo.xpEarnedOn(StatKey.str, today), 80);
      expect(await repo.xpEarnedOn(StatKey.str, DateTime(2026, 10, 5)), 20);
      expect(await repo.xpEarnedOn(StatKey.vit, today), 99);
      expect(await repo.xpEarnedOn(StatKey.cha, today), 0);
    });

    test('capRelevantXpEarnedOn mengecualikan XP quest', () async {
      await repo.award(
        stat: StatKey.intelligence,
        amount: 50,
        sourceType: XpSourceType.activity,
      );
      await repo.award(
        stat: StatKey.intelligence,
        amount: 40,
        sourceType: XpSourceType.quest,
      );
      await repo.award(
        stat: StatKey.intelligence,
        amount: 20,
        sourceType: XpSourceType.finance,
      );

      expect(await repo.xpEarnedOn(StatKey.intelligence, today), 110);
      expect(await repo.capRelevantXpEarnedOn(StatKey.intelligence, today), 70);
    });

    test('xpHistory mengembalikan seri per hari dalam jendela', () async {
      await repo.award(
        stat: StatKey.str,
        amount: 50,
        sourceType: XpSourceType.activity,
        occurredAt: today,
      );
      await repo.award(
        stat: StatKey.str,
        amount: 20,
        sourceType: XpSourceType.activity,
        occurredAt: today,
      );
      // Semua sumber XP dijumlahkan (termasuk quest) pada grafik.
      await repo.award(
        stat: StatKey.str,
        amount: 999,
        sourceType: XpSourceType.quest,
        occurredAt: today,
      );
      await repo.award(
        stat: StatKey.str,
        amount: 15,
        sourceType: XpSourceType.activity,
        occurredAt: DateTime(2026, 10, 5, 20),
      );
      await repo.award(
        stat: StatKey.vit,
        amount: 7,
        sourceType: XpSourceType.activity,
        occurredAt: today,
      );

      final series = await repo.xpHistory(StatKey.str, days: 7);

      expect(series, hasLength(2));
      expect(series[0].day, DateTime(2026, 10, 5));
      expect(series[0].xp, 15);
      expect(series[1].xp, 1069); // 50 + 20 + 999 dari quest
    });

    test('totalXp menjumlahkan seluruh ledger stat', () async {
      await repo.award(
        stat: StatKey.wlt,
        amount: 5,
        sourceType: XpSourceType.finance,
      );
      await repo.award(
        stat: StatKey.wlt,
        amount: 100,
        sourceType: XpSourceType.achievement,
        occurredAt: DateTime(2026, 9, 1),
      );

      expect(await repo.totalXp(StatKey.wlt), 105);
    });
  });

  group('removeBySource', () {
    test(
      'menghapus event sumber terkait lalu menghitung ulang cache',
      () async {
        await repo.award(
          stat: StatKey.str,
          amount: 60,
          sourceType: XpSourceType.activity,
          sourceId: 7,
        );
        await repo.award(
          stat: StatKey.str,
          amount: 50,
          sourceType: XpSourceType.activity,
          sourceId: 7,
        );
        await repo.award(
          stat: StatKey.str,
          amount: 10,
          sourceType: XpSourceType.activity,
          sourceId: 8,
        );
        await repo.award(
          stat: StatKey.str,
          amount: 20,
          sourceType: XpSourceType.achievement,
        );

        await repo.removeBySource(XpSourceType.activity, 7);

        final events = await db.select(db.xpEvents).get();
        expect(events, hasLength(2));
        expect(events.any((e) => e.sourceId == 7), isFalse);
        expect(statOf(await repo.getStats(), StatKey.str).totalXp, 30);
      },
    );

    test('level cache turun setelah event dihapus', () async {
      await repo.award(
        stat: StatKey.intelligence,
        amount: 300,
        sourceType: XpSourceType.activity,
        sourceId: 1,
      );
      await repo.removeBySource(XpSourceType.activity, 1);

      final stat = statOf(await repo.getStats(), StatKey.intelligence);
      expect(stat.totalXp, 0);
      expect(stat.level, 1);
    });

    test('sumber yang tidak ada tidak mengubah apa pun', () async {
      await repo.award(
        stat: StatKey.str,
        amount: 25,
        sourceType: XpSourceType.activity,
        sourceId: 1,
      );

      await repo.removeBySource(XpSourceType.activity, 999);

      expect(await db.select(db.xpEvents).get(), hasLength(1));
      expect(statOf(await repo.getStats(), StatKey.str).totalXp, 25);
    });
  });

  test('recalculateAll memperbaiki cache yang tidak sinkron', () async {
    await repo.award(
      stat: StatKey.str,
      amount: 300,
      sourceType: XpSourceType.activity,
    );

    await (db.update(db.stats)..where((t) => t.statKey.equals('STR'))).write(
      const StatsCompanion(totalXp: Value(9999), level: Value(42)),
    );

    await repo.recalculateAll();

    final row = await (db.select(
      db.stats,
    )..where((t) => t.statKey.equals('STR'))).getSingle();
    expect(row.totalXp, 300);
    expect(row.level, 3);
  });

  test('watchStats memancarkan kondisi terbaru', () async {
    final expectation = expectLater(
      repo.watchStats(),
      emitsThrough(
        predicate<List<StatProgress>>(
          (stats) => statOf(stats, StatKey.intelligence).totalXp == 45,
        ),
      ),
    );

    await repo.award(
      stat: StatKey.intelligence,
      amount: 45,
      sourceType: XpSourceType.activity,
    );

    await expectation;
  });
}
