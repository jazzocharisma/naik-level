/// Weekly Challenge entity (Rilis 1.1 feature).
///
/// Target & status klaim disimpan di tabel `settings` yang sudah ada;
/// progress (currentXp) diturunkan dari ledger `xp_events` — tidak perlu
/// migrasi skema baru.
class WeeklyChallenge {
  const WeeklyChallenge({
    required this.targetXp,
    required this.weekStart,
    required this.weekEnd,
    required this.currentXp,
    this.isClaimed = false,
  });

  final int targetXp;
  final DateTime weekStart;
  final DateTime weekEnd;
  final int currentXp;
  final bool isClaimed;

  /// Progress 0-100.
  int get progressPercent {
    if (targetXp <= 0) return 0;
    return (currentXp * 100 ~/ targetXp).clamp(0, 100);
  }

  /// Fraksi progress 0.0-1.0 untuk progress bar.
  double get progressFraction => (progressPercent / 100).clamp(0.0, 1.0);

  /// Target tercapai (belum tentu sudah diklaim).
  bool get isGoalReached => currentXp >= targetXp;

  /// Selesai & bonus sudah diberikan.
  bool get isCompleted => isClaimed;

  /// Hari tersisa termasuk hari ini. [now] wajib di-inject dari Clock.
  int daysLeft(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(weekEnd.year, weekEnd.month, weekEnd.day);
    final diff = last.difference(today).inDays;
    return (diff + 1).clamp(0, 7);
  }

  /// Apakah pemain "on track": XP saat ini sudah mencapai proporsi yang
  /// diharapkan berdasarkan hari yang sudah berlalu.
  bool isOnTrack(DateTime now) {
    const totalDays = 7;
    final daysLeftCount = daysLeft(now);
    final daysPassed = totalDays - daysLeftCount;
    if (daysPassed <= 0) return true;
    final expectedXp = (targetXp * daysPassed) ~/ totalDays;
    return currentXp >= expectedXp;
  }

  WeeklyChallenge copyWith({
    int? targetXp,
    DateTime? weekStart,
    DateTime? weekEnd,
    int? currentXp,
    bool? isClaimed,
  }) {
    return WeeklyChallenge(
      targetXp: targetXp ?? this.targetXp,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      currentXp: currentXp ?? this.currentXp,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}