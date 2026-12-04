import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/quests/quest_templates.dart';

void main() {
  test('menyediakan minimal 15 template', () {
    expect(defaultQuestTemplates.length, greaterThanOrEqualTo(15));
  });

  test('id unik, setiap main punya ≥1 substep', () {
    final ids = defaultQuestTemplates.map((t) => t.id).toSet();
    expect(ids.length, defaultQuestTemplates.length);

    final mains = defaultQuestTemplates
        .where((t) => t.questType == QuestType.main)
        .toList();
    expect(mains, isNotEmpty);
    expect(mains.every((t) => t.steps.isNotEmpty), isTrue);
  });

  test('reward XP mengikuti rentang PRD 7.5', () {
    for (final template in defaultQuestTemplates) {
      final (min, max) = switch (template.questType) {
        QuestType.daily => (20, 50),
        QuestType.weekly => (80, 200),
        QuestType.main => (300, 1000),
      };
      expect(
        template.rewardXp,
        inInclusiveRange(min, max),
        reason: '${template.id} (${template.questType.name})',
      );
    }
  });
}
