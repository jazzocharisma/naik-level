import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/streak_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/activity_category.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/domain/entities/streak.dart';
import 'package:naik_level/features/home/streak_provider.dart';

class _FixedClock implements Clock {
  _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

Future<AsyncValue<Streak>> waitForStreak(ProviderContainer container) async {
  final subscription = container.listen(streakProvider, (_, _) {});
  try {
    for (var i = 0; i < 50; i++) {
      final state = container.read(streakProvider);
      if (state.value != null) {
        return state;
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    throw StateError('provider tidak berhasil dalam waktu yang wajar');
  } finally {
    subscription.close();
  }
}

void main() {
  late AppDatabase db;
  late _FixedClock clock;
  late StreakRepository streak;
  late ActivityRepository activity;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = _FixedClock(DateTime(2026, 10, 10, 9));
    streak = StreakRepository(db, clock: clock);
    activity = ActivityRepository(
      db,
      xpRepository: XpRepository(db, clock: clock),
      clock: clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<ActivityCategory> category() async {
    final categories = await activity.getCategories();
    return categories.first;
  }

  group('StreakRepository', () {
    test('round-trip setStreak / getStreak', () async {
      final set = Streak(
        currentDays: 3,
        lastRecordedDate: DateTime(2026, 10, 10),
        unusedFreezes: 1,
        lastFreezeWeek: 3,
      );

      await streak.setStreak(set);

      final got = await streak.getStreak();
      expect(got, isNotNull);
      expect(got!.currentDays, 3);
      expect(got.lastRecordedDate, DateTime(2026, 10, 10));
      expect(got.unusedFreezes, 1);
      expect(got.lastFreezeWeek, 3);
    });

    test('deriveStreak jumlah beruntun oldest → newest', () async {
      final gym = await category();
      final logs = [
        for (final day in [
          DateTime(2026, 10, 8, 9),
          DateTime(2026, 10, 9, 9),
          DateTime(2026, 10, 10, 9),
        ])
          (await activity.create(
            categoryId: gym.id,
            durationMinutes: 30,
            difficulty: Difficulty.normal,
            loggedAt: day,
          )).log,
      ];

      final derived = StreakRepository.deriveStreak(logs)!;
      expect(derived.currentDays, 3);
      expect(derived.lastRecordedDate, DateTime(2026, 10, 10));
    });

    test('deriveStreak memberi reset ke 1 bila ada gap', () async {
      final gym = await category();
      final logs = [
        (await activity.create(
          categoryId: gym.id,
          durationMinutes: 30,
          difficulty: Difficulty.normal,
          loggedAt: DateTime(2026, 10, 8, 9),
        )).log,
        (await activity.create(
          categoryId: gym.id,
          durationMinutes: 30,
          difficulty: Difficulty.normal,
          loggedAt: DateTime(2026, 10, 10, 9),
        )).log,
      ];

      final derived = StreakRepository.deriveStreak(logs)!;
      expect(derived.currentDays, 1);
      expect(derived.lastRecordedDate, DateTime(2026, 10, 10));
    });

    test('deriveStreak memakai freeze bila ada jeda', () async {
      final gym = await category();
      final logs = [
        (await activity.create(
          categoryId: gym.id,
          durationMinutes: 30,
          difficulty: Difficulty.normal,
          loggedAt: DateTime(2026, 10, 9, 9),
        )).log,
      ];
      // Simulasi freeze sebelum log ke 10 Oktober.
      final state = (await streak.getStreak())!.copyWith(unusedFreezes: 1);
      await streak.setStreak(state);

      final derived = StreakRepository.deriveStreak([
        logs.single,
        (await activity.create(
          categoryId: gym.id,
          durationMinutes: 30,
          difficulty: Difficulty.normal,
          loggedAt: DateTime(2026, 10, 10, 9),
        )).log,
      ], current: state)!;

      expect(derived.currentDays, 2);
    });
  });

  group('streakProvider', () {
    test('provider membuat streak dari log aktivitas', () async {
      final gym = await category();
      await activity.create(
        categoryId: gym.id,
        durationMinutes: 30,
        difficulty: Difficulty.normal,
        loggedAt: DateTime(2026, 10, 10, 9),
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(container.dispose);

      // Listen supay provider bisa jalan, lalu poll sampai ada AsyncData.
      final state = await waitForStreak(container);

      final data = state.value;
      expect(data?.currentDays, 1);
      expect(data?.lastRecordedDate.month, 10);
      expect(await streak.getStreak(), isNotNull);
    });
  });
}
