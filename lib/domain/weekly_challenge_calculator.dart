import 'package:naik_level/core/game_config.dart';

/// Kalkulator murni untuk Weekly Challenge (tanpa Flutter).
///
/// Semua tanggal dihitung dalam zona lokal.
abstract final class WeeklyChallengeCalculator {
  /// Bonus XP untuk challenge yang berhasil diselesaikan.
  static int bonusXp(int targetXp) {
    return (targetXp * GameConfig.weeklyCompletionBonusMultiplier).toInt();
  }

  /// Rentang minggu berjalan [Senin 00:00 — Minggu 23:59:59.999].
  static ({DateTime start, DateTime end}) currentWeekRange(DateTime now) {
    final local = now.toLocal();
    final weekday = local.weekday; // Senin = 1
    final monday = DateTime(local.year, local.month, local.day - weekday + 1);
    final sunday = DateTime(
      monday.year,
      monday.month,
      monday.day + 6,
      23,
      59,
      59,
      999,
    );
    return (start: monday, end: sunday);
  }

  /// Rentang minggu berjalan dari [now] bila challenge lama sudah lewat.
  /// True bila [weekEnd] sudah sebelum awal minggu berjalan.
  static bool isStale(DateTime weekEnd, DateTime now) {
    final range = currentWeekRange(now);
    return weekEnd.isBefore(range.start);
  }
}