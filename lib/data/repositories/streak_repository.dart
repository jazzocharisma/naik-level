import 'package:drift/drift.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/streak.dart';
import 'package:naik_level/domain/streak_calculator.dart';

/// Streak pemain (PRD F9) — persistensi menggunakan Drift (sumber eksklusif
/// adalah odometer aktivitas, dilihat oleh callers).
class StreakRepository {
  StreakRepository(this._db, {required this.clock});

  final AppDatabase _db;
  final Clock clock;

  /// Current Streak di DB (null = baru — hanya bila baris belum ada).
  Future<Streak?> getStreak() async {
    final rows = await _db.select(_db.streakState).get();
    if (rows.isEmpty) {
      return null;
    }
    final row = rows.first;
    return Streak(
      currentDays: row.currentDays,
      lastRecordedDate: row.lastRecordedDate ?? DateTime(1970, 1, 2),
      unusedFreezes: row.unusedFreezes,
      lastFreezeWeek: row.lastFreezeWeek,
    );
  }

  Future<void> setStreak(Streak streak) async {
    await (_db.update(_db.streakState)..where((t) => t.id.equals(0))).write(
      StreakStateCompanion(
        currentDays: Value(streak.currentDays),
        lastRecordedDate: Value(streak.lastRecordedDate.toUtc()),
        unusedFreezes: Value(streak.unusedFreezes),
        lastFreezeWeek: Value(streak.lastFreezeWeek),
      ),
    );
  }

  /// Turunan Streak dari log aktivitas, oldest → newest (PRD F9-AC1).
  /// Log diurutkan otomatis berdasarkan `loggedAt`.
  static Streak? deriveStreak(List<ActivityLog> logs, {Streak? current}) {
    final sorted = List.of(logs);
    sorted.sort((a, b) => a.loggedAt.toLocal().compareTo(b.loggedAt.toLocal()));

    Streak? state = current;
    for (final log in sorted) {
      state = const StreakCalculator().applyActivity(
        state,
        log.loggedAt.toLocal(),
      );
    }
    return state;
  }
}
