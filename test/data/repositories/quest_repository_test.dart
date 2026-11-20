import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/quest_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/quests/quest_calculator.dart';

class _FixedClock implements Clock {
  _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  late AppDatabase db;
  late _FixedClock clock;
  late XpRepository xp;
  late QuestRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = _FixedClock(DateTime(2026, 10, 6, 9));
    xp = XpRepository(db, clock: clock);
    repo = QuestRepository(db, xpRepository: xp, clock: clock);
  });

  tearDown(() async {
    await db.close();
  });

  group('quest seeding', () {
    test('seeds minimal 15 template, main punya substeps', () async {
      final all = await repo.getQuests();
      expect(all.length, greaterThanOrEqualTo(15));

      final mains = all.where((q) => q.questType == QuestType.main).toList();
      expect(mains, isNotEmpty);
      for (final main in mains) {
        expect(await repo.getSteps(main.id), isNotEmpty, reason: main.title);
      }
    });
  });

  group('create', () {
    test('create manual + validasi kosong', () async {
      final q = await repo.createQuest(
        title: 'Latihan hati',
        questType: QuestType.daily,
        stat: StatKey.vit,
        rewardXp: 40,
      );

      expect(q.id, greaterThan(0));
      expect(q.templateId, isNull);
      expect(await repo.getSteps(q.id), isEmpty);

      expect(
        () => repo.createQuest(
          title: '',
          questType: QuestType.daily,
          stat: StatKey.vit,
          rewardXp: 40,
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.createQuest(
          title: 'reward 0',
          questType: QuestType.daily,
          stat: StatKey.vit,
          rewardXp: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('complete', () {
    test('completeQuest set doneOn + award XP stat + DIS bonus', () async {
      final q = await repo.createQuest(
        title: 'Daily gym',
        questType: QuestType.daily,
        stat: StatKey.vit,
        rewardXp: 50,
      );

      await repo.completeQuest(q.id);

      expect(await xp.totalXp(StatKey.vit), 50);
      expect(await xp.totalXp(StatKey.dis), const QuestCalculator().disBonusXp);

      final updated = await repo.getQuest(q.id);
      expect(updated!.doneOn, isNotNull);
      expect(repo.isDue(updated), isFalse); // hari ini sudah selesai
    });

    test('tidak bisa menyelesaikan quest dua kali', () async {
      final q = await repo.createQuest(
        title: 'Sekali saja',
        questType: QuestType.daily,
        stat: StatKey.vit,
        rewardXp: 40,
      );

      await repo.completeQuest(q.id);
      await expectLater(repo.completeQuest(q.id), throwsStateError);

      expect(await xp.totalXp(StatKey.vit), 40);
      expect(await xp.totalXp(StatKey.dis), 10);
    });

    test('deadline lewat → gagal tanpa XP (PRD F6-AC6)', () async {
      final q = await repo.createQuest(
        title: 'Telat',
        questType: QuestType.daily,
        stat: StatKey.vit,
        rewardXp: 40,
        deadline: clock.now().subtract(const Duration(days: 1)),
      );

      await expectLater(repo.completeQuest(q.id), throwsStateError);
      expect(await xp.totalXp(StatKey.vit), 0);
      expect(await xp.totalXp(StatKey.dis), 0);
    });

    test('Main Quest butuh semua sub-langkah selesai', () async {
      final q = await repo.createQuest(
        title: 'Proyek besar',
        questType: QuestType.main,
        stat: StatKey.intelligence,
        rewardXp: 100,
        steps: const [
          QuestStep(index: 0, title: 'A', done: false),
          QuestStep(index: 1, title: 'B', done: false),
        ],
      );

      await expectLater(repo.completeQuest(q.id), throwsStateError);

      await repo.updateStep(q.id, 0, true);
      await expectLater(repo.completeQuest(q.id), throwsStateError);

      await repo.updateStep(q.id, 1, true);
      await repo.completeQuest(q.id);

      expect(await xp.totalXp(StatKey.intelligence), 100);
    });

    test('maksimal 5 quest ber-XP per hari (PRD 7.5)', () async {
      final quests = <Quest>[];
      for (var i = 0; i < GameConfig.maxQuestXpPerDay + 1; i++) {
        quests.add(
          await repo.createQuest(
            title: 'Quest $i',
            questType: QuestType.daily,
            stat: StatKey.intelligence,
            rewardXp: 10,
          ),
        );
      }

      for (var i = 0; i < GameConfig.maxQuestXpPerDay; i++) {
        await repo.completeQuest(quests[i].id);
      }

      await expectLater(repo.completeQuest(quests.last.id), throwsStateError);

      expect(
        await xp.totalXp(StatKey.intelligence),
        GameConfig.maxQuestXpPerDay * 10,
      );
    });
  });

  group('steps & progress', () {
    test('updateStep toggle → stepProgress 0.5 → 1', () async {
      final q = await repo.createQuest(
        title: 'Plan',
        questType: QuestType.main,
        stat: StatKey.dis,
        rewardXp: 30,
        steps: const [
          QuestStep(index: 0, title: 'A', done: false),
          QuestStep(index: 1, title: 'B', done: false),
        ],
      );

      expect(await repo.stepProgress(q), 0);
      await repo.updateStep(q.id, 0, true);
      expect(await repo.stepProgress(q), 0.5);
      await repo.updateStep(q.id, 1, true);
      expect(await repo.stepProgress(q), 1);
    });
  });
}
