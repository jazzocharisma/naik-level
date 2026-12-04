import 'package:drift/drift.dart';
import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/weekly_challenge.dart';
import 'package:naik_level/domain/weekly_challenge_calculator.dart';

/// Repository Weekly Challenge (Rilis 1.1).
///
/// Target & status klaim disimpan di tabel `settings` yang sudah ada,
/// progress (total XP) diturunkan dari ledger `xp_events`. Tidak ada
/// migrasi skema baru, dan ledger tetap menjadi satu-satunya sumber XP.
class WeeklyChallengeRepository {
  WeeklyChallengeRepository(this._db, {required this.clock});

  final AppDatabase _db;
  final Clock clock;

  static const _keyTargetXp = 'weekly_challenge_target_xp';
  static const _keyWeekStart = 'weekly_challenge_week_start';
  static const _keyWeekEnd = 'weekly_challenge_week_end';
  static const _keyClaimed = 'weekly_challenge_claimed';

  /// Challenge minggu berjalan; `null` bila pengguna belum menetapkan target.
  ///
  /// Bila target tersimpan ternyata milik minggu yang sudah lewat, challenge
  /// otomatis digeser ke minggu berjalan dengan progress baru dari 0.
  Future<WeeklyChallenge?> getCurrentChallenge() async {
    final settings = await _settingsMap();
    final target = int.tryParse(settings[_keyTargetXp] ?? '') ?? 0;
    if (target <= 0) return null;

    var start = DateTime.tryParse(settings[_keyWeekStart] ?? '')?.toLocal();
    var end = DateTime.tryParse(settings[_keyWeekEnd] ?? '')?.toLocal();
    if (start == null || end == null) {
      final range = WeeklyChallengeCalculator.currentWeekRange(clock.now());
      start = range.start;
      end = range.end;
    }

    // Rotasi otomatis ke minggu berjalan.
    var claimed = (settings[_keyClaimed] ?? 'false') == 'true';
    if (WeeklyChallengeCalculator.isStale(end, clock.now())) {
      final range = WeeklyChallengeCalculator.currentWeekRange(clock.now());
      start = range.start;
      end = range.end;
      claimed = false;
      await _db.transaction(() async {
        await _setSetting(_keyWeekStart, start!.toIso8601String());
        await _setSetting(_keyWeekEnd, end!.toIso8601String());
        await _setSetting(_keyClaimed, 'false');
      });
    }

    final currentXp = await xpInWeek(start, end);

    return WeeklyChallenge(
      targetXp: target,
      weekStart: start,
      weekEnd: end,
      currentXp: currentXp,
      isClaimed: claimed,
    );
  }

  /// Tetapkan target challenge untuk minggu berjalan.
  Future<void> setTarget(int targetXp) async {
    if (targetXp <= 0) {
      throw ArgumentError.value(targetXp, 'targetXp', 'harus > 0');
    }
    final range = WeeklyChallengeCalculator.currentWeekRange(clock.now());
    await _db.transaction(() async {
      await _setSetting(_keyTargetXp, targetXp.toString());
      await _setSetting(_keyWeekStart, range.start.toIso8601String());
      await _setSetting(_keyWeekEnd, range.end.toIso8601String());
      await _setSetting(_keyClaimed, 'false');
    });
  }

  /// Ubah target tanpa mengubah progress minggu berjalan.
  Future<void> updateTarget(int targetXp) async {
    if (targetXp <= 0) {
      throw ArgumentError.value(targetXp, 'targetXp', 'harus > 0');
    }
    await _setSetting(_keyTargetXp, targetXp.toString());
  }

  /// Tandai bonus challenge sudah diklaim.
  Future<void> markClaimed() => _setSetting(_keyClaimed, 'true');

  /// Hapus challenge sepenuhnya.
  Future<void> clear() async {
    await _db.transaction(() async {
      await (_db.delete(_db.settings)..where(
            (t) => t.key.isIn([
              _keyTargetXp,
              _keyWeekStart,
              _keyWeekEnd,
              _keyClaimed,
            ]),
          ))
          .go();
    });
  }

  /// Total XP dari seluruh ledger stat dalam rentang tanggal lokal.
  Future<int> xpInWeek(DateTime start, DateTime end) async {
    final startKey = localDateKey(start);
    final endKey = localDateKey(end);
    final sum = _db.xpEvents.amount.sum();

    final row = await (_db.selectOnly(_db.xpEvents)
          ..addColumns([sum])
          ..where(_db.xpEvents.occurredOn.isBetweenValues(startKey, endKey)))
        .getSingle();

    return row.read(sum) ?? 0;
  }

  /// Default target dari konfigurasi game.
  static int get defaultTarget => GameConfig.defaultWeeklyTargetXp;

  Future<Map<String, String>> _settingsMap() async {
    final rows = await _db.select(_db.settings).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> _setSetting(String key, String value) async {
    await _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }
}