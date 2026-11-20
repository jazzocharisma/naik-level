import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/activity_repository_provider.dart';
import 'package:naik_level/data/repositories/streak_repository.dart';
import 'package:naik_level/data/repositories/streak_repository_provider.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/streak.dart';
import 'package:naik_level/domain/streak_calculator.dart';

/// Streak sekarang (PRD F9).
///
/// Fitur utama (PRD F9-AC1): ada ≥1 aktivitas atau quest selesai → hari aktif.
/// Sumber utama: log aktivitas (watchLogs), diamati setiap kali log baru
/// muncul. Refill Freez (PRD F9-AC2) dipanggil di sync.
final streakProvider = StreamProvider<Streak>((ref) {
  // Watch semua refs segera (tidak pakai `ref` setelah async gap).
  final repository = ref.watch(streakRepositoryProvider);
  final activity = ref.watch(activityRepositoryProvider);
  final clock = ref.watch(clockProvider);

  return _streakStream(repository, activity, clock);
});

Stream<Streak> _streakStream(
  StreakRepository repository,
  ActivityRepository activity,
  Clock clock,
) async* {
  yield await _sync(repository, activity, clock);
  yield* activity
      .watchLogs()
      .asyncMap((_) => _sync(repository, activity, clock))
      .distinct(_sameStreak);
}

Future<Streak> _sync(
  StreakRepository repository,
  ActivityRepository activity,
  Clock clock,
) async {
  final logs = await activity.watchLogs().first;

  final stored = await repository.getStreak();
  final derived = StreakRepository.deriveStreak(logs, current: stored);

  final state = const StreakCalculator().applyFreezeRefill(
    derived ??
        Streak(
          currentDays: 0,
          lastRecordedDate: DateTime(1970, 1, 2),
          unusedFreezes: 0,
          lastFreezeWeek: 0,
        ),
    clock.now(),
  );

  if (!_sameStreak(stored, state)) {
    await repository.setStreak(state);
  }

  return state;
}

bool _sameStreak(Streak? a, Streak? b) {
  if (a == null || b == null) {
    return false;
  }
  return a.currentDays == b.currentDays &&
      a.lastRecordedDate.toUtc().millisecondsSinceEpoch ==
          b.lastRecordedDate.toUtc().millisecondsSinceEpoch &&
      a.unusedFreezes == b.unusedFreezes &&
      a.lastFreezeWeek == b.lastFreezeWeek;
}
