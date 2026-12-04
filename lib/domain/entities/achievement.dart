enum AchievementRarity { common, rare, epic, legendary }

class Achievement {
  final String id;
  final String name;
  final String description;
  final AchievementRarity rarity;
  final bool Function(AchievementEvaluationContext context) isSatisfied;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.rarity,
    required this.isSatisfied,
  });
}

class AchievementEvaluationContext {
  final Map<String, int> statLevels;
  final int globalLevel;
  final int currentStreak;
  final int totalActivities;
  final Map<String, int> totalXpPerStat;

  const AchievementEvaluationContext({
    required this.statLevels,
    required this.globalLevel,
    required this.currentStreak,
    required this.totalActivities,
    required this.totalXpPerStat,
  });
}
