import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/achievement_engine.dart';
import 'package:naik_level/domain/entities/achievement.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

void main() {
  late AchievementEngine engine;

  setUp(() {
    engine = const AchievementEngine();
  });

  group('AchievementEngine Logic', () {
    test('deteksi achievement Langkah Pertama', () {
      const ctx = AchievementEvaluationContext(
        statLevels: {},
        globalLevel: 1,
        currentStreak: 0,
        totalActivities: 1,
        totalXpPerStat: {},
      );

      final newlyUnlocked = engine.evaluate(
        context: ctx,
        alreadyUnlockedIds: [],
      );

      expect(newlyUnlocked, contains('first_step'));
    });

    test('deteksi achievement streak', () {
      const ctx = AchievementEvaluationContext(
        statLevels: {},
        globalLevel: 1,
        currentStreak: 7,
        totalActivities: 10,
        totalXpPerStat: {},
      );

      final newlyUnlocked = engine.evaluate(
        context: ctx,
        alreadyUnlockedIds: [],
      );

      expect(newlyUnlocked, contains('consistent'));
      expect(newlyUnlocked, contains('small_fire'));
    });

    test('deteksi achievement level stat', () {
      final ctx = AchievementEvaluationContext(
        statLevels: {StatKey.str.name: 5},
        globalLevel: 2,
        currentStreak: 1,
        totalActivities: 5,
        totalXpPerStat: const {},
      );

      final newlyUnlocked = engine.evaluate(
        context: ctx,
        alreadyUnlockedIds: [],
      );

      expect(newlyUnlocked, contains('str_novice'));
    });

    test('tidak mendeteksi yang sudah terbuka', () {
      const ctx = AchievementEvaluationContext(
        statLevels: {},
        globalLevel: 1,
        currentStreak: 3,
        totalActivities: 5,
        totalXpPerStat: {},
      );

      final newlyUnlocked = engine.evaluate(
        context: ctx,
        alreadyUnlockedIds: ['small_fire'],
      );

      expect(newlyUnlocked, isNot(contains('small_fire')));
    });

    test('deteksi achievement Seimbang', () {
      final ctx = AchievementEvaluationContext(
        statLevels: {
          for (var s in StatKey.values) s.name: 5,
        },
        globalLevel: 10,
        currentStreak: 1,
        totalActivities: 50,
        totalXpPerStat: const {},
      );

      final newlyUnlocked = engine.evaluate(
        context: ctx,
        alreadyUnlockedIds: [],
      );

      expect(newlyUnlocked, contains('balanced'));
    });
  });
}
