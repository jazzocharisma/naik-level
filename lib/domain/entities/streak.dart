/// Streak pemain (PRD F9). Bentuk pure — no Flutter/Riverpod/Drift deps.
///
/// Streak berdasarkan aktivitas: ada ≥1 aktivitas di hari X → aktif.
/// Nilai `currentDays` adalah jumlah hari aktif beruntun, `lastRecordedDate`
/// bakal digunakan pada lompatan hari pada case selanjutnya (misalnya gap
/// > 1 dengan freeze sisa).
class Streak {
  const Streak({
    required this.currentDays,
    required this.lastRecordedDate,
    required this.unusedFreezes,
    required this.lastFreezeWeek,
  });

  /// Jumlah hari aktif beruntun (0 jika belum pernah aktif).
  final int currentDays;

  /// Tanggal aktivitas terakhir (waktu lokal).
  final DateTime lastRecordedDate;

  /// Jatah freeze yang belum dipakai (0..[StreakCalculator.maxUnusedFreezes]).
  final int unusedFreezes;

  /// ID minggu terakhir kali freeze diklaim — untuk memicu refill jatah
  /// per minggu (lihat [StreakCalculator.applyFreezeRefill]).
  final int lastFreezeWeek;

  Streak copyWith({
    int? currentDays,
    DateTime? lastRecordedDate,
    int? unusedFreezes,
    int? lastFreezeWeek,
  }) {
    return Streak(
      currentDays: currentDays ?? this.currentDays,
      lastRecordedDate: lastRecordedDate ?? this.lastRecordedDate,
      unusedFreezes: unusedFreezes ?? this.unusedFreezes,
      lastFreezeWeek: lastFreezeWeek ?? this.lastFreezeWeek,
    );
  }
}
