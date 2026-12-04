import 'dart:math' as math;

import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/domain/entities/streak.dart';

/// Kalkulator Streak (PRD F9): miota logika "Hari aktif" & bonus XP.
///
/// Pure di domain layer: semua input/output eksplisit, tanpa I/O, sehingga
/// mudah di-unit-test.
class StreakCalculator {
  const StreakCalculator();

  /// Jatah freeze maksimal yang bisa ditabung (PRD F9-AC2).
  static const int maxUnusedFreezes = GameConfig.maxStreakFreezes;

  static final _epoch = DateTime.utc(1970, 1, 1);

  /// ID minggu (`Duration`-based, triggernya 7-day epoch) untuk filtering.
  static int weekKey(DateTime day) {
    return startOfLocalDay(day).difference(_epoch).inDays ~/ 7;
  }

  /// Memperbarui [state] setelah ada aktivitas pada [activityDay].
  ///
  /// Semantik (PRD F9-AC1/AC2):
  /// - [state] null (belum aktif) → streak baru 1 hari.
  /// - Aktivitas hari sama dengan yang tercatat → tidak berubah.
  /// - Aktivitas hari berikutnya → streak bertambah 1.
  /// - Jeda 1 hari ke atas → streak di-reset ke 1, atau bertambah 1 bila masih
  ///   punya freeze yang belum dipakai (freeze dipakai otomatis).
  /// - [activityDay] sebelum tanggal aktivitas terakhir → tidak berdampak.
  Streak? applyActivity(Streak? state, DateTime activityDay) {
    final newLast = startOfLocalDay(activityDay);

    if (state == null) {
      return Streak(
        currentDays: 1,
        lastRecordedDate: newLast,
        unusedFreezes: 0,
        lastFreezeWeek: weekKey(newLast),
      );
    }

    final gap = newLast.difference(state.lastRecordedDate).inDays;
    if (gap <= 0) {
      return state;
    }

    if (gap == 1) {
      return state.copyWith(
        currentDays: state.currentDays + 1,
        lastRecordedDate: newLast,
      );
    }

    // Jeda > 1 hari: dipakai freeze otomatis bila ada.
    if (state.unusedFreezes > 0) {
      return state.copyWith(
        currentDays: state.currentDays + 1,
        unusedFreezes: state.unusedFreezes - 1,
        lastRecordedDate: newLast,
      );
    }

    return state.copyWith(currentDays: 1, lastRecordedDate: newLast);
  }

  /// Memperbarui streak setelah melewati minggu baru. Jika punya jatah freeze
  /// dan belum pernah dipakai minggu ini, tambah 1 (kap 2).
  ///
  /// [today] dipakai untuk cek minggu baru.
  Streak applyFreezeRefill(Streak state, DateTime today) {
    if (state.unusedFreezes >= maxUnusedFreezes) {
      return state;
    }
    final week = weekKey(today);
    if (state.lastFreezeWeek == week) {
      return state;
    }
    return state.copyWith(
      unusedFreezes: state.unusedFreezes + 1,
      lastFreezeWeek: week,
    );
  }

  /// Pertumbuhan XP streak (PRD F9-AC3): +5% per 7 hari, maks +25%.
  int bonusPercent(int currentDays) {
    if (currentDays <= 0) {
      return 0;
    }
    final steps = currentDays ~/ GameConfig.streakDaysPerStep;
    final percent = (steps * GameConfig.streakBonusPerStep * 100).round();
    final cap = (GameConfig.maxStreakBonus * 100).round();
    return math.min(percent, cap);
  }

  /// Bonus XP dihitung dari [baseXp] (XP dari aktivitas terakhir/aktif).
  int bonusXp(int baseXp, int currentDays) {
    final pct = bonusPercent(currentDays);
    if (pct == 0) {
      return baseXp;
    }
    return baseXp + baseXp * pct ~/ 100;
  }
}
