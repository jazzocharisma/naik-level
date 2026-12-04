import 'package:naik_level/domain/entities/stat_key.dart';

/// Tipe periode recap (PRD F10).
enum PeriodType { weekly, monthly, allTime }

/// Satu pencapaian/tonggak sejarah dalam linimasa recap.
class TimelineMilestone {
  const TimelineMilestone({
    required this.title,
    required this.subtitle,
    required this.occurredAt,
    required this.iconCode,
  });

  final String title;
  final String subtitle;
  final DateTime occurredAt;
  final String iconCode;
}

/// Agregat data untuk satu periode recap (mingguan, bulanan, all-time).
class RecapPeriod {
  const RecapPeriod({
    required this.periodType,
    required this.startDate,
    required this.endDate,
    required this.totalXpEarned,
    required this.activitiesLogged,
    required this.questsCompleted,
    required this.achievementsUnlocked,
    required this.statProgressionMap,
    required this.topStatKey,
    required this.totalExpense,
    required this.totalIncome,
    this.dailyActivityCounts = const {},
    this.milestones = const [],
  });

  final PeriodType periodType;
  final DateTime startDate;
  final DateTime endDate;

  /// Total XP dari semua stat selama periode ini.
  final int totalXpEarned;

  /// Jumlah aktivitas dicatat.
  final int activitiesLogged;

  /// Jumlah quest selesai.
  final int questsCompleted;

  /// Jumlah achievement dibuka bulan ini.
  final int achievementsUnlocked;

  /// Map stat → total XP earned dalam periode ini (untuk delta/progress).
  final Map<StatKey, int> statProgressionMap;

  /// Stat yang paling naik (dengan XP terbanyak).
  final StatKey? topStatKey;

  /// Total pengeluaran bulan ini (Rupiah).
  final int totalExpense;

  /// Total pemasukan bulan ini (Rupiah).
  final int totalIncome;

  /// Peta tanggal (yyyy-MM-dd) -> jumlah aktivitas (untuk heatmap).
  final Map<String, int> dailyActivityCounts;

  /// Linimasa milestone penting selama periode ini.
  final List<TimelineMilestone> milestones;

  /// Saldo bersih = pemasukan - pengeluaran.
  int get netBalance => totalIncome - totalExpense;

  /// Periode human-readable (e.g. "2026-11 (Nov)" untuk monthly).
  String get periodLabel {
    return switch (periodType) {
      PeriodType.weekly => 'Minggu ${_getWeekOfYear(startDate)}',
      PeriodType.monthly => '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}',
      PeriodType.allTime => 'Sejak awal',
    };
  }

  static int _getWeekOfYear(DateTime date) {
    final firstDayOfYear = DateTime(date.year);
    final dayOfYear = date.difference(firstDayOfYear).inDays + 1;
    return ((dayOfYear + firstDayOfYear.weekday - 1) / 7).ceil();
  }
}
