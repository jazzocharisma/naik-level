import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/activity_category.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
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
  late XpRepository xp;
  late ActivityRepository repo;

  final today = DateTime(2026, 10, 6, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = _FixedClock(today);
    xp = XpRepository(db, clock: clock);
    repo = ActivityRepository(db, xpRepository: xp, clock: clock);
  });

  tearDown(() async {
    await db.close();
  });

  Future<ActivityCategory> category(String name) async {
    final categories = await repo.getCategories();
    return categories.singleWhere((c) => c.name == name);
  }

  group('kategori', () {
    test('database baru berisi minimal 20 kategori bawaan', () async {
      final categories = await repo.getCategories();

      expect(categories.length, greaterThanOrEqualTo(20));
      expect(categories.first.name, 'Latihan Beban');
      expect(categories.first.stat, StatKey.str);
      expect(categories.first.isCustom, isFalse);
      expect(categories.every((c) => c.icon.isNotEmpty), isTrue);
    });
  });

  group('preview', () {
    test('menghitung XP tanpa menulis apa pun', () async {
      final gym = await category('Latihan Beban');

      final preview = await repo.preview(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      expect(preview.rawXp, 90);
      expect(preview.cappedXp, 90);
      expect(await db.select(db.activityLogs).get(), isEmpty);
      expect(await db.select(db.xpEvents).get(), isEmpty);
    });

    test('memperhitungkan XP yang sudah didapat hari ini', () async {
      final gym = await category('Latihan Beban');
      await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      final preview = await repo.preview(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      expect(preview.rawXp, 90);
      expect(preview.earnedToday, 90);
      expect(preview.cappedXp, 60); // 30 @100% + 60 @50%
      expect(preview.isCapped, isTrue);
    });

    test('excludeLogId mengabaikan XP log yang sedang diedit', () async {
      final gym = await category('Latihan Beban');
      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      final preview = await repo.preview(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
        excludeLogId: result.log.id,
      );

      expect(preview.earnedToday, 0);
      expect(preview.cappedXp, 90);
      expect(preview.isCapped, isFalse);
    });
  });

  group('create', () {
    test('menulis log, ledger, dan cache stat', () async {
      final gym = await category('Latihan Beban');

      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
        note: '  sesi pagi  ',
      );
      final log = result.log;

      expect(result.xpEarned, 90);
      expect(log.note, 'sesi pagi');
      expect(log.difficulty, Difficulty.normal);

      final logs = await db.select(db.activityLogs).get();
      expect(logs, hasLength(1));
      expect(logs.single.categoryId, gym.id);
      expect(logs.single.durationMin, 60);

      final events = await db.select(db.xpEvents).get();
      expect(events, hasLength(1));
      expect(events.single.statKey, 'STR');
      expect(events.single.amount, 90);
      expect(events.single.sourceType, XpSourceType.activity.code);
      expect(events.single.sourceId, log.id);

      final stats = await xp.getStats();
      expect(stats.singleWhere((s) => s.statKey == StatKey.str).totalXp, 90);
    });

    test('melaporkan kondisi stat sebelum dan sesudah', () async {
      final gym = await category('Latihan Beban');
      await xp.award(
        stat: StatKey.str,
        amount: 90,
        sourceType: XpSourceType.activity,
        sourceId: 999,
      );

      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      // 90 XP sudah didapat → entri 90 XP berikutnya terkena cap jadi 60 XP.
      expect(result.before.totalXp, 90);
      expect(result.before.level, 1);
      expect(result.after.totalXp, 150);
      expect(result.after.level, 2);
      expect(result.leveledUp, isTrue);
    });

    test('leveledUp false bila level tidak berubah', () async {
      final gym = await category('Latihan Beban');

      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 30,
        difficulty: Difficulty.normal,
      );

      expect(result.before.level, 1);
      expect(result.after.level, 1);
      expect(result.leveledUp, isFalse);
    });

    test('log berikutnya terkena diminishing returns', () async {
      final gym = await category('Latihan Beban');

      final first = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );
      final second = await repo.create(
        categoryId: gym.id,
        durationMinutes: 20,
        difficulty: Difficulty.normal,
      );
      final third = await repo.create(
        categoryId: gym.id,
        durationMinutes: 20,
        difficulty: Difficulty.normal,
      );

      expect(first.xpEarned, 90);
      expect(second.xpEarned, 30); // menembus batas 120
      expect(third.xpEarned, 15); // 30 XP @50%

      final stats = await xp.getStats();
      expect(stats.singleWhere((s) => s.statKey == StatKey.str).totalXp, 135);
    });

    test('cap penuh: log tetap dibuat tanpa event XP', () async {
      final gym = await category('Latihan Beban');
      await xp.award(
        stat: StatKey.str,
        amount: 300,
        sourceType: XpSourceType.activity,
        sourceId: 999,
      );

      final log = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      expect(log.xpEarned, 0);
      expect(await db.select(db.activityLogs).get(), hasLength(1));
      expect(await db.select(db.xpEvents).get(), hasLength(1));
    });

    test('daily cap dihitung terpisah per stat', () async {
      final gym = await category('Latihan Beban');
      final book = await category('Membaca');

      await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );
      final reading = await repo.create(
        categoryId: book.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      expect(reading.xpEarned, 60); // rate 1.0, belum ada XP INT
    });

    test('log mundur tercatat pada tanggal tersebut', () async {
      final gym = await category('Latihan Beban');
      final yesterday = today.subtract(const Duration(days: 1));

      final log = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
        loggedAt: yesterday,
      );

      expect(await xp.xpEarnedOn(StatKey.str, yesterday), 90);
      expect(await xp.xpEarnedOn(StatKey.str, today), 0);

      final after = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );
      expect(after.xpEarned, 90); // cap hari ini belum terpakai
      expect(log.xpEarned, 90);
    });

    test('menolak log lebih dari 7 hari ke belakang', () async {
      final gym = await category('Latihan Beban');

      expect(
        () => repo.create(
          categoryId: gym.id,
          durationMinutes: 60,
          difficulty: Difficulty.normal,
          loggedAt: today.subtract(const Duration(days: 8)),
        ),
        throwsArgumentError,
      );
    });

    test('menolak durasi di luar 1..1440 menit', () async {
      final gym = await category('Latihan Beban');

      expect(
        () => repo.create(
          categoryId: gym.id,
          durationMinutes: 0,
          difficulty: Difficulty.normal,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.create(
          categoryId: gym.id,
          durationMinutes: 1441,
          difficulty: Difficulty.normal,
        ),
        throwsArgumentError,
      );
    });

    test('menolak kategori yang tidak ada', () async {
      expect(
        () => repo.create(
          categoryId: 9999,
          durationMinutes: 30,
          difficulty: Difficulty.easy,
        ),
        throwsArgumentError,
      );
    });
  });

  group('update', () {
    test('mengubah field dan menulis ulang XP tanpa menggandakan', () async {
      final gym = await category('Latihan Beban');
      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
        note: 'lama',
      );

      final updated = await repo.update(
        id: result.log.id,
        categoryId: gym.id,
        durationMinutes: 30,
        difficulty: Difficulty.hard,
        note: '  baru  ',
      );

      expect(updated.durationMinutes, 30);
      expect(updated.difficulty, Difficulty.hard);
      expect(updated.note, 'baru');
      expect(updated.xpEarned, 59); // 45 * 1.3, log lama diabaikan cap-nya

      final logs = await db.select(db.activityLogs).get();
      expect(logs, hasLength(1));
      expect(logs.single.durationMin, 30);

      final events = await db.select(db.xpEvents).get();
      expect(events, hasLength(1));
      expect(events.single.amount, 59);
      expect(events.single.sourceId, result.log.id);
      expect(await xp.totalXp(StatKey.str), 59);
    });

    test('memindahkan XP ke stat baru saat kategori berubah', () async {
      final gym = await category('Latihan Beban');
      final book = await category('Membaca');
      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      final updated = await repo.update(
        id: result.log.id,
        categoryId: book.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      expect(updated.categoryId, book.id);
      expect(updated.xpEarned, 60);
      expect(await xp.totalXp(StatKey.str), 0);
      expect(await xp.totalXp(StatKey.intelligence), 60);

      final stats = await xp.getStats();
      expect(stats.singleWhere((s) => s.statKey == StatKey.str).totalXp, 0);
      expect(
        stats.singleWhere((s) => s.statKey == StatKey.intelligence).totalXp,
        60,
      );
    });

    test('menolak log yang tidak ada', () async {
      final gym = await category('Latihan Beban');

      expect(
        () => repo.update(
          id: 999,
          categoryId: gym.id,
          durationMinutes: 30,
          difficulty: Difficulty.normal,
        ),
        throwsArgumentError,
      );
    });

    test('menolak tanggal baru di luar jendela backdate', () async {
      final gym = await category('Latihan Beban');
      final result = await repo.create(
        categoryId: gym.id,
        durationMinutes: 30,
        difficulty: Difficulty.normal,
      );

      expect(
        () => repo.update(
          id: result.log.id,
          categoryId: gym.id,
          durationMinutes: 30,
          difficulty: Difficulty.normal,
          loggedAt: DateTime(2026, 9, 1, 9),
        ),
        throwsArgumentError,
      );
    });
  });

  group('delete', () {
    test('menghapus log dan XP lalu menghitung ulang cache', () async {
      final gym = await category('Latihan Beban');
      final log = await repo.create(
        categoryId: gym.id,
        durationMinutes: 60,
        difficulty: Difficulty.normal,
      );

      await repo.delete(log.log.id);

      expect(await db.select(db.activityLogs).get(), isEmpty);
      expect(await db.select(db.xpEvents).get(), isEmpty);
      expect(await xp.totalXp(StatKey.str), 0);

      final stats = await xp.getStats();
      expect(stats.singleWhere((s) => s.statKey == StatKey.str).totalXp, 0);
    });
  });

  group('watchLogs', () {
    test('memfilter per hari dan per stat, terbaru lebih dulu', () async {
      final gym = await category('Latihan Beban');
      final book = await category('Membaca');
      final yesterday = today.subtract(const Duration(days: 1));

      final old = await repo.create(
        categoryId: gym.id,
        durationMinutes: 30,
        difficulty: Difficulty.normal,
        loggedAt: yesterday,
      );
      clock.current = DateTime(2026, 10, 6, 10);
      final latest = await repo.create(
        categoryId: gym.id,
        durationMinutes: 45,
        difficulty: Difficulty.hard,
      );
      clock.current = DateTime(2026, 10, 6, 11);
      await repo.create(
        categoryId: book.id,
        durationMinutes: 30,
        difficulty: Difficulty.easy,
      );

      final todayLogs = await repo.watchLogs(day: today).first;
      expect(todayLogs, hasLength(2));
      expect(todayLogs.map((l) => l.id), isNot(contains(old.log.id)));

      final strLogs = await repo.watchLogs(stat: StatKey.str).first;
      expect(strLogs.map((l) => l.id).toList(), [latest.log.id, old.log.id]);

      final intLogs = await repo.watchLogs(stat: StatKey.intelligence).first;
      expect(intLogs, hasLength(1));
    });
  });
}
