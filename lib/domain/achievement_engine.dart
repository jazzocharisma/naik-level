import 'entities/achievement.dart';
import 'entities/stat_key.dart';

class AchievementEngine {
  const AchievementEngine();

  List<Achievement> get allAchievements => [
        Achievement(
          id: 'first_step',
          name: 'Langkah Pertama',
          description: 'Catat aktivitas pertama',
          rarity: AchievementRarity.common,
          isSatisfied: (ctx) => ctx.totalActivities >= 1,
        ),
        Achievement(
          id: 'small_fire',
          name: 'Api Kecil',
          description: 'Streak 3 hari',
          rarity: AchievementRarity.common,
          isSatisfied: (ctx) => ctx.currentStreak >= 3,
        ),
        Achievement(
          id: 'consistent',
          name: 'Konsisten',
          description: 'Streak 7 hari',
          rarity: AchievementRarity.rare,
          isSatisfied: (ctx) => ctx.currentStreak >= 7,
        ),
        Achievement(
          id: 'unstoppable',
          name: 'Tak Terhentikan',
          description: 'Streak 30 hari',
          rarity: AchievementRarity.epic,
          isSatisfied: (ctx) => ctx.currentStreak >= 30,
        ),
        Achievement(
          id: 'legend_discipline',
          name: 'Legenda Disiplin',
          description: 'Streak 100 hari',
          rarity: AchievementRarity.legendary,
          isSatisfied: (ctx) => ctx.currentStreak >= 100,
        ),
        // Stats
        ...StatKey.values.map((s) => Achievement(
              id: '${s.name}_novice',
              name: 'Pemula ${s.name.toUpperCase()}',
              description: '${s.name.toUpperCase()} Level 5',
              rarity: AchievementRarity.common,
              isSatisfied: (ctx) => (ctx.statLevels[s.name] ?? 1) >= 5,
            )),
        ...StatKey.values.map((s) => Achievement(
              id: '${s.name}_expert',
              name: 'Ahli ${s.name.toUpperCase()}',
              description: '${s.name.toUpperCase()} Level 20',
              rarity: AchievementRarity.epic,
              isSatisfied: (ctx) => (ctx.statLevels[s.name] ?? 1) >= 20,
            )),
        Achievement(
          id: 'balanced',
          name: 'Seimbang',
          description: 'Semua stat ≥ Level 5',
          rarity: AchievementRarity.epic,
          isSatisfied: (ctx) => StatKey.values.every((s) => (ctx.statLevels[s.name] ?? 1) >= 5),
        ),
        Achievement(
          id: 'hero',
          name: 'Pahlawan',
          description: 'Level global 25',
          rarity: AchievementRarity.legendary,
          isSatisfied: (ctx) => ctx.globalLevel >= 25,
        ),
      ];

  List<String> evaluate({
    required AchievementEvaluationContext context,
    required List<String> alreadyUnlockedIds,
  }) {
    final unlockedSet = alreadyUnlockedIds.toSet();
    return allAchievements
        .where((a) => !unlockedSet.contains(a.id))
        .where((a) => a.isSatisfied(context))
        .map((a) => a.id)
        .toList();
  }
}
