import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/quests/quest_calculator.dart';
import 'package:naik_level/domain/streak_calculator.dart';

final now = DateTime(2026, 10, 6, 9);

Quest _q({
  int id = 1,
  String title = 'Quest',
  QuestType questType = QuestType.daily,
  DateTime? doneOn,
  DateTime? deadline,
  List<QuestStep> steps = const [],
}) {
  return Quest(
    id: id,
    title: title,
    questType: questType,
    stat: StatKey.str,
    rewardXp: 50,
    deadline: deadline,
    doneOn: doneOn,
    steps: steps,
    templateId: null,
  );
}

void main() {
  group('QuestCalculator.isDue', () {
    test('Daily: belum diselesaikan → due; selesaian hari ini → tidak due', () {
      expect(const QuestCalculator().isDue(_q(), now), isTrue);
      expect(const QuestCalculator().isDue(_q(doneOn: now), now), isFalse);
      expect(
        const QuestCalculator().isDue(_q(doneOn: DateTime(2026, 10, 5)), now),
        isTrue,
      );
    });

    test('Weekly: reset minggu (gunakan weekKey)', () {
      // worker (2026,10,6) dalam minggu manapun, ambil date+8tanggal dipastikan berbeda weekKey.
      final doneLastWeek = DateTime(2026, 10, 1);
      expect(
        StreakCalculator.weekKey(now),
        greaterThan(StreakCalculator.weekKey(doneLastWeek)),
        reason: 'so test premiss holds',
      );
      expect(
        const QuestCalculator().isDue(
          _q(questType: QuestType.weekly, doneOn: doneLastWeek),
          now,
        ),
        isTrue,
      );

      // Done sama minggu → tidak due.
      expect(
        const QuestCalculator().isDue(
          _q(questType: QuestType.weekly, doneOn: now),
          now,
        ),
        isFalse,
      );
    });

    test('Main: sekali saja — done → tidak due lagi', () {
      expect(
        const QuestCalculator().isDue(
          _q(questType: QuestType.main, doneOn: null),
          now,
        ),
        isTrue,
      );
      expect(
        const QuestCalculator().isDue(
          _q(questType: QuestType.main, doneOn: now),
          now,
        ),
        isFalse,
      );
    });
  });

  group('QuestCalculator.tryActivate', () {
    test('deadline lewat → null, masih di depan → quest', () {
      final quest = _q(deadline: DateTime(2026, 10, 7));

      expect(const QuestCalculator().tryActivate(quest, now), same(quest));

      final past = _q(deadline: DateTime(2026, 10, 5));
      expect(const QuestCalculator().tryActivate(past, now), isNull);
    });
  });

  group('QuestCalculator.stepProgress', () {
    test('0 bila kosong, 0.5 bila setengah, 1 bila semua done', () {
      final empty = _q(questType: QuestType.main);
      expect(const QuestCalculator().stepProgress(empty), 0);

      final half = _q(
        questType: QuestType.main,
        steps: [
          const QuestStep(index: 0, title: 'A', done: true),
          const QuestStep(index: 1, title: 'B', done: false),
        ],
      );
      expect(const QuestCalculator().stepProgress(half), 0.5);

      final all = _q(
        questType: QuestType.main,
        steps: [
          const QuestStep(index: 0, title: 'A', done: true),
          const QuestStep(index: 1, title: 'B', done: true),
        ],
      );
      expect(const QuestCalculator().stepProgress(all), 1);
    });
  });

  group('QuestCalculator.disBonus', () {
    test('10% dari reward, cap 15', () {
      const calc = QuestCalculator();

      expect(calc.disBonus(50), 5);
      expect(calc.disBonus(30), 3);
      expect(calc.disBonus(999), 15); // cap
    });
  });
}
