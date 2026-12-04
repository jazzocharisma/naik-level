import 'package:naik_level/domain/entities/difficulty.dart';

/// Satu baris log aktivitas (tabel `activity_logs`, PRD F4).
class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.categoryId,
    required this.durationMinutes,
    required this.difficulty,
    required this.note,
    required this.loggedAt,
    required this.xpEarned,
  });

  final int id;
  final int categoryId;
  final int durationMinutes;
  final Difficulty difficulty;
  final String? note;

  /// Instan UTC kapan aktivitas terjadi.
  final DateTime loggedAt;

  /// XP yang benar-benar dikreditkan ke ledger saat log dibuat.
  final int xpEarned;
}
