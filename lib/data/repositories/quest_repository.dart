import 'package:drift/drift.dart';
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

  /// Semua quests (terbaru dulu by id).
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

  /// Selesaikan quest (PRD F6-AC3): set `doneOn`, award XP ke stat terkait +
  /// bonus DIS (10% reward, cap 15).
  Future<Quest> completeQuest(int id) async {
    final quest = await _getQuest(id);
    final now = clock.now().toUtc();

    await (_db.update(_db.quests)..where((t) => t.id.equals(id))).write(
      QuestsCompanion(id: Value(id), doneOn: Value(now)),
    );

    if (quest.rewardXp > 0) {
      await xpRepository.award(
        stat: quest.stat,
        amount: quest.rewardXp,
        sourceType: XpSourceType.quest,
        sourceId: id,
      );
    }

    final dis = _calculator.disBonus(quest.rewardXp);
    if (dis > 0) {
      await xpRepository.award(
        stat: StatKey.dis,
        amount: dis,
        sourceType: XpSourceType.quest,
        sourceId: id,
      );
    }

    return quest.copyWith(doneOn: now);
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
    return Quest(
      id: row.id,
      title: row.title,
      questType: QuestType.values.byName(row.questType),
      stat: StatKey.fromCode(row.statKey),
      rewardXp: row.rewardXp,
      deadline: row.deadline,
      doneOn: row.doneOn,
      steps: steps,
      templateId: row.templateId,
    );
  }

  QuestStep _toStep(QuestStepRow row) {
    return QuestStep(index: row.stepIndex, title: row.title, done: row.done);
  }
}
