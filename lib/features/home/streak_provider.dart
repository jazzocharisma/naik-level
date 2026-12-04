import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/repositories/activity_repository_provider.dart';
import 'package:naik_level/data/repositories/streak_repository.dart';
import 'package:naik_level/data/repositories/streak_repository_provider.dart';
import 'package:naik_level/domain/entities/streak.dart';
import 'package:naik_level/domain/streak_calculator.dart';

/// Streak sekarang (PRD F9).
///
/// Snapshot current streak, dihitung dari log aktivitas + refill freeze.
/// Tidak reaktif terhadap log baru; UI refresh saat navigasi.
final streakProvider = FutureProvider<Streak>((ref) async {
  final repository = ref.watch(streakRepositoryProvider);
  final activity = ref.watch(activityRepositoryProvider);
  final clock = ref.watch(clockProvider);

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

  if (stored == null ||
      stored.currentDays != state.currentDays ||
      stored.lastRecordedDate.toUtc().millisecondsSinceEpoch !=
          state.lastRecordedDate.toUtc().millisecondsSinceEpoch ||
      stored.unusedFreezes != state.unusedFreezes ||
      stored.lastFreezeWeek != state.lastFreezeWeek) {
    await repository.setStreak(state);
  }

  return state;
});
