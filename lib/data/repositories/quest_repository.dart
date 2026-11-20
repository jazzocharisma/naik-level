import 'package:drift/drift.dart';
import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';
import 'package:naik_level/domain/quests/quest_calculator.dart';

/// Misi & quest (PRD F6) — misi harian/mingguan/utama, reward XP, bonus DIS.
class QuestRepository {
  QuestRepository(this._db, {required this.xpRepository, required this.clock});

  static const QuestCalculator _calculator = QuestCalculator();

  final AppDatabase _db;
  final XpRepository xpRepository;
  final Clock clock;

  /// Semua quest, urut id. Stream agar UI ikut berubah saat quest selesai.
  ///
  /// Quest dan substep diambil lewat satu query join (bukan query bersarang di
  /// dalam callback stream) supaya tidak memicu deadlock stream Drift.
  Stream<List<Quest>> watchQuests() {
    final query =
        _db.select(_db.quests).join([
            leftOuterJoin(
              _db.questSteps,
              _db.questSteps.questId.equalsExp(_db.quests.id),
            ),
          ])
          ..orderBy([
            OrderingTerm.asc(_db.quests.id),
            OrderingTerm.asc(_db.questSteps.stepIndex),
          ]);

    return query.watch().map((rows) {
      final questsById = <int, Quest>{};
      final stepsByQuest = <int, List<QuestStep>>{};

      for (final row in rows) {
        final questRow = row.readTable(_db.quests);
        questsById.putIfAbsent(questRow.id, () => _questFromRow(questRow));

        final stepRow = row.readTableOrNull(_db.questSteps);
        if (stepRow != null) {
          stepsByQuest
              .putIfAbsent(questRow.id, () => <QuestStep>[])
              .add(_toStep(stepRow));
        }
      }

      return [
        for (final quest in questsById.values)
          quest.copyWith(steps: stepsByQuest[quest.id] ?? const []),
      ]..sort((a, b) => a.id.compareTo(b.id));
    });
  }

  /// Snapshot semua quest, urut id.
  Future<List<Quest>> getQuests() async {
    final rows = await (_db.select(
      _db.quests,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return [for (final row in rows) await _toQuest(row)];
  }

  Future<Quest?> getQuest(int id) async {
    final row = await (_db.select(
      _db.quests,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toQuest(row);
  }

  /// Substeps (Main Quest).
  Future<List<QuestStep>> getSteps(int questId) async {
    final rows =
        await (_db.select(_db.questSteps)
              ..where((t) => t.questId.equals(questId))
              ..orderBy([(t) => OrderingTerm.asc(t.stepIndex)]))
            .get();
    return [for (final row in rows) _toStep(row)];
  }

  /// Buat quest manual (PRD F6-AC2) — bisa dari template dulu atau manual.
  Future<Quest> createQuest({
    required String title,
    required QuestType questType,
    required StatKey stat,
    required int rewardXp,
    DateTime? deadline,
    List<QuestStep> steps = const [],
  }) async {
    if (title.trim().isEmpty || title.length > 40) {
      throw ArgumentError('judul quest harus 1-40 karakter');
    }
    if (rewardXp <= 0) {
      throw ArgumentError('rewardXp harus > 0');
    }

    final id = await _db
        .into(_db.quests)
        .insert(
          QuestsCompanion.insert(
            title: title.trim(),
            questType: questType.name,
            statKey: stat.code,
            rewardXp: rewardXp,
            deadline: Value(deadline),
          ),
        );

    for (var i = 0; i < steps.length; i++) {
      await _db
          .into(_db.questSteps)
          .insert(
            QuestStepsCompanion.insert(
              questId: id,
              stepIndex: steps[i].index,
              title: steps[i].title,
              done: Value(steps[i].done),
            ),
          );
    }

    final row = await (_db.select(
      _db.quests,
    )..where((t) => t.id.equals(id))).getSingle();
    return _toQuest(row);
  }

  /// Toggle substep (PRD F6-AC4).
  Future<void> updateStep(int questId, int stepIndex, bool done) async {
    await (_db.update(_db.questSteps)
          ..where((t) => t.questId.equals(questId))
          ..where((t) => t.stepIndex.equals(stepIndex)))
        .write(
          QuestStepsCompanion(
            questId: Value(questId),
            stepIndex: Value(stepIndex),
            done: Value(done),
          ),
        );
  }

  /// Selesaikan quest (PRD F6-AC3, 7.5).
  ///
  /// Syarat: quest belum selesai untuk periode ini, deadline belum lewat,
  /// semua sub-langkah Main Quest sudah dicentang, dan batas 5 quest ber-XP
  /// per hari belum tercapai. Reward: XP stat terkait + **+10 XP DIS** flat
  /// (hanya bila tepat waktu).
  Future<Quest> completeQuest(int id) async {
    final quest = await _getQuest(id);
    final now = clock.now();

    if (!isDue(quest)) {
      throw StateError('Quest "${quest.title}" sudah diselesaikan.');
    }
    if (deadlinePassed(quest)) {
      throw StateError('Deadline quest "${quest.title}" sudah lewat.');
    }
    if (quest.questType == QuestType.main &&
        quest.steps.isNotEmpty &&
        quest.steps.any((step) => !step.done)) {
      throw StateError('Selesaikan semua sub-langkah "${quest.title}" dahulu.');
    }

    final completions = await xpRepository.questCompletionsOn(now);
    if (completions >= GameConfig.maxQuestXpPerDay) {
      throw StateError(
        'Batas ${GameConfig.maxQuestXpPerDay} quest ber-XP per hari tercapai.',
      );
    }

    final completedAt = now.toUtc();
    await _db.transaction(() async {
      await (_db.update(_db.quests)..where((t) => t.id.equals(id))).write(
        QuestsCompanion(doneOn: Value(completedAt)),
      );

      await xpRepository.award(
        stat: quest.stat,
        amount: quest.rewardXp,
        sourceType: XpSourceType.quest,
        sourceId: id,
        occurredAt: now,
      );

      await xpRepository.award(
        stat: StatKey.dis,
        amount: _calculator.disBonusXp,
        sourceType: XpSourceType.quest,
        sourceId: id,
        occurredAt: now,
      );
    });

    return quest.copyWith(doneOn: completedAt);
  }

  /// Apakah quest bisa diselesaikan hari ini (Daily: reset tiap hari, Weekly:
  /// reset Senin, Main: sekali).
  bool isDue(Quest quest) => _calculator.isDue(quest, clock.now());

  /// Apakah deadline telampau lewat (PRD F6-AC6).
  bool deadlinePassed(Quest quest) {
    final deadline = quest.deadline;
    if (deadline == null) {
      return false;
    }
    return deadline.isBefore(clock.now());
  }

  /// Apakah quest dalam jendela deadline (PRD F6-AC6: gagal tanpa XP).
  bool inDeadline(Quest quest) =>
      _calculator.tryActivate(quest, clock.now()) != null;

  /// Fraction completed substeps (PRD F6-AC4).
  Future<double> stepProgress(Quest quest) async {
    if (quest.questType != QuestType.main) {
      return 1;
    }
    final steps = await getSteps(quest.id);
    return _calculator.stepProgress(quest.copyWith(steps: steps));
  }

  Future<Quest> _getQuest(int id) async {
    final quest = await getQuest(id);
    if (quest == null) {
      throw ArgumentError.value(id, 'id', 'quest tidak ditemukan');
    }
    return quest;
  }

  Future<Quest> _toQuest(QuestRow row) async {
    final steps = await getSteps(row.id);
    return _questFromRow(row).copyWith(steps: steps);
  }

  Quest _questFromRow(QuestRow row) {
    return Quest(
      id: row.id,
      title: row.title,
      questType: QuestType.values.byName(row.questType),
      stat: StatKey.fromCode(row.statKey),
      rewardXp: row.rewardXp,
      deadline: row.deadline,
      doneOn: row.doneOn,
      steps: const [],
      templateId: row.templateId,
    );
  }

  QuestStep _toStep(QuestStepRow row) {
    return QuestStep(index: row.stepIndex, title: row.title, done: row.done);
  }
}
