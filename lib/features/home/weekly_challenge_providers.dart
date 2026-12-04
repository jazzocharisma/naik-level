import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/repositories/weekly_challenge_repository_provider.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/weekly_challenge.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';
import 'package:naik_level/domain/weekly_challenge_calculator.dart';

final weeklyChallengeProvider = FutureProvider.autoDispose<WeeklyChallenge?>(
  (ref) => ref.watch(weeklyChallengeRepositoryProvider).getCurrentChallenge(),
);

final weeklyBonusAvailableProvider = Provider<bool>((ref) {
  final challenge = ref.watch(weeklyChallengeProvider).asData?.value;
  return challenge?.isGoalReached == true && challenge?.isClaimed == false;
});

final weeklyNowProvider = Provider<DateTime>((ref) {
  return ref.watch(clockProvider).now();
});

class WeeklyChallengeView {
  const WeeklyChallengeView({
    required this.challenge,
    required this.isOnTrack,
    required this.daysLeft,
  });

  final WeeklyChallenge? challenge;
  final bool isOnTrack;
  final int daysLeft;
}

final weeklyChallengeViewProvider = Provider<AsyncValue<WeeklyChallengeView>>((ref) {
  final now = ref.watch(weeklyNowProvider);
  return ref.watch(weeklyChallengeProvider).whenData((challenge) {
    return WeeklyChallengeView(
      challenge: challenge,
      isOnTrack: challenge?.isOnTrack(now) ?? false,
      daysLeft: challenge?.daysLeft(now) ?? 7,
    );
  });
});

final weeklyChallengeActionsProvider = Provider<WeeklyChallengeActions>(
  (ref) => WeeklyChallengeActions(ref),
);

class WeeklyChallengeActions {
  WeeklyChallengeActions(this._ref);
  final Ref _ref;

  Future<void> setTarget(int targetXp) async {
    await _ref.read(weeklyChallengeRepositoryProvider).setTarget(targetXp);
    _ref.invalidate(weeklyChallengeProvider);
  }

  Future<void> updateTarget(int targetXp) async {
    await _ref.read(weeklyChallengeRepositoryProvider).updateTarget(targetXp);
    _ref.invalidate(weeklyChallengeProvider);
  }

  Future<void> clear() async {
    await _ref.read(weeklyChallengeRepositoryProvider).clear();
    _ref.invalidate(weeklyChallengeProvider);
  }

  Future<int> claimBonus() async {
    final repo = _ref.read(weeklyChallengeRepositoryProvider);
    final challenge = await repo.getCurrentChallenge();
    if (challenge == null || challenge.isClaimed || !challenge.isGoalReached) {
      return 0;
    }
    final bonus = WeeklyChallengeCalculator.bonusXp(challenge.targetXp);
    await _ref.read(xpRepositoryProvider).award(
          stat: StatKey.dis,
          amount: bonus,
          sourceType: XpSourceType.weeklyChallenge,
        );
    await repo.markClaimed();
    _ref.invalidate(weeklyChallengeProvider);
    return bonus;
  }
}
