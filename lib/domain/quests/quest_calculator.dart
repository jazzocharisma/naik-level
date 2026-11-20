import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/streak_calculator.dart';

/// Kalkulator Quest (PRD F6). Pure di domain layer: aktifasi, deadline,
/// isDue, step progress (AC4).
class QuestCalculator {
  const QuestCalculator();

  /// Bonus DIS bila quest selesai (PRD F6-AC3): 10% dari rewardXp, cap 15.
  static const int disBonusPercent = 10;
  static const int disBonusCap = 15;

  /// Bendam DIS bila reward.
  int disBonus(int rewardXp) {
    return _clamp(rewardXp * disBonusPercent ~/ 100, 0, disBonusCap);
  }

  /// Apakah quest "tangga" buat hari ini?
  ///
  /// Untuk type **Daily**: selesai hari sama → tidak boleh lagi selesai hari itu (harus
  /// lompat hari? Tidak — just-past-but... artinya, quest yang sudah selesai *today* return false).
  ///
  /// Untuk type **Weekly**: reset minggu Senin (via [StreakCalculator.weekKey]).
  ///
  /// Untuk type **Main**: selesai sekali (punya doneOn).
  bool isDue(Quest quest, DateTime now) {
    final doneOn = quest.doneOn;
    if (doneOn == null) {
      return true;
    }

    switch (quest.questType) {
      case QuestType.daily:
        // Daily repeat: hanya dibolehkan ulang pada hari berbeda.
        return localDateKey(startOfLocalDay(now)) !=
            localDateKey(doneOn.toLocal());
      case QuestType.weekly:
        return StreakCalculator.weekKey(startOfLocalDay(now)) !=
            StreakCalculator.weekKey(doneOn.toLocal());
      case QuestType.main:
        return false;
    }
  }

  /// Aktifasi quest bila deadlinenya belum lewat (PRD F6-AC6: "gagal" bila
  /// deadline lewat — tanpa xp penalty).
  ///
  /// Return [Quest?] dengan bebas: null = gagal (deadline telampau),
  /// non-null = quest bisa dicapai.
  Quest? tryActivate(Quest quest, DateTime now) {
    final deadline = quest.deadline;
    if (deadline != null && deadline.isBefore(now)) {
      return null;
    }
    return quest;
  }

  /// Fraction completed (0..1) dari substeps Main Quest (PRD F6-AC4).
  double stepProgress(Quest quest) {
    final steps = quest.steps;
    if (steps.isEmpty) {
      return 0;
    }
    return steps.where((s) => s.done).length / steps.length;
  }

  static int _clamp(int value, int min, int max) {
    if (value < min) {
      return min;
    }
    if (value > max) {
      return max;
    }
    return value;
  }
}
