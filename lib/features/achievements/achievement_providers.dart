import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/repositories/achievement_repository_provider.dart';
import 'package:naik_level/data/repositories/streak_repository_provider.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/achievement_engine.dart';
import 'package:naik_level/domain/entities/achievement.dart';
import 'package:naik_level/features/achievements/widgets/achievement_popup.dart';

/// List ID achievement yang sudah dibuka (dari DB).
final achievementUnlockedIdsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(achievementRepositoryProvider).getUnlockedIds();
});

/// Notifier untuk evaluasi dan buka achievement baru.
class AchievementNotifier extends AsyncNotifier<List<String>> {
  static const _engine = AchievementEngine();

  @override
  Future<List<String>> build() {
    return ref.watch(achievementRepositoryProvider).getUnlockedIds();
  }

  /// Evaluasi achievement dari kondisi sekarang.
  /// Panggil setelah menyimpan aktivitas atau menyelesaikan quest.
  Future<void> evaluateAndUnlock({required BuildContext context}) async {
    final repo = ref.read(achievementRepositoryProvider);
    final unlockedIds = await repo.getUnlockedIds();

    final stats = await ref.read(xpRepositoryProvider).getStats();
    final statLevels = {
      for (final s in stats) s.statKey.name: s.level,
    };
    final globalLevel = stats.fold(0, (sum, s) => sum + s.level);
    final totalXpPerStat = {
      for (final s in stats) s.statKey.name: s.totalXp,
    };

    final streakState = await ref.read(streakRepositoryProvider).getStreak();
    final currentStreak = streakState?.currentDays ?? 0;

    final hasAnyActivity = totalXpPerStat.values.any((xp) => xp > 0);
    final totalActivities = hasAnyActivity ? 1 : 0;

    final evalContext = AchievementEvaluationContext(
      statLevels: statLevels,
      globalLevel: globalLevel,
      currentStreak: currentStreak,
      totalActivities: totalActivities,
      totalXpPerStat: totalXpPerStat,
    );

    final newIds = _engine.evaluate(
      context: evalContext,
      alreadyUnlockedIds: unlockedIds,
    );

    if (newIds.isEmpty) return;

    for (final id in newIds) {
      await repo.unlock(id);
      final achievement =
          _engine.allAchievements.firstWhere((a) => a.id == id);

      if (context.mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AchievementPopup(achievement: achievement),
        );
      }
    }

    ref.invalidate(achievementUnlockedIdsProvider);
    ref.invalidateSelf();
  }
}

final achievementNotifierProvider =
    AsyncNotifierProvider<AchievementNotifier, List<String>>(
  AchievementNotifier.new,
);
