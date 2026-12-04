import 'package:naik_level/domain/entities/stat_key.dart';

/// Tiga tipe quest (PRD F6-AC1).
enum QuestType {
  /// Reset tiap hari.
  daily,

  /// Reset tiap Minggu (Senin).
  weekly,

  /// Tujuan jangka panjang dengan checklist substeps (AC4).
  main,
}

/// Satu substep pada quest type Main (PRD F6-AC4).
class QuestStep {
  const QuestStep({
    required this.index,
    required this.title,
    required this.done,
  });

  final int index;
  final String title;
  final bool done;
}

/// Satu misi yang berhasil. Untuk template bisa diisi dari [QuestTemplate];
/// manual dibuat langsung dengan judul, reward, tipe & deadline.
class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.questType,
    required this.stat,
    required this.rewardXp,
    required this.deadline,
    required this.doneOn,
    required this.steps,
    required this.templateId,
  });

  final int id;
  final String title;
  final QuestType questType;
  final StatKey stat;
  final int rewardXp;

  /// Opsional — deadline deadline maksimal lebih awal bisa diatur (AC1, AC6).
  final DateTime? deadline;

  /// Tanggal quest terakhir diselesaikan (null = belum pernah).
  final DateTime? doneOn;

  /// Substeps Main Quest (PRD F6-AC4).
  final List<QuestStep> steps;

  /// ID template bila misi ini dari default (AC2); null untuk manual.
  final String? templateId;

  Quest copyWith({
    int? id,
    String? title,
    QuestType? questType,
    StatKey? stat,
    int? rewardXp,
    DateTime? deadline,
    DateTime? doneOn,
    List<QuestStep>? steps,
    String? templateId,
  }) {
    return Quest(
      id: id ?? this.id,
      title: title ?? this.title,
      questType: questType ?? this.questType,
      stat: stat ?? this.stat,
      rewardXp: rewardXp ?? this.rewardXp,
      deadline: deadline ?? this.deadline,
      doneOn: doneOn ?? this.doneOn,
      steps: steps ?? this.steps,
      templateId: templateId ?? this.templateId,
    );
  }
}
