import 'package:drift/drift.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/stat_day_point.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';
import 'package:naik_level/domain/level_calculator.dart';

/// Akses ke ledger XP (`xp_events`) dan cache `stats` (PRD 7.8).
///
/// Ledger adalah **sumber kebenaran**. Setiap perubahan XP menulis satu baris
/// ledger, lalu cache `stats.total_xp`/`level` dihitung ulang di transaksi yang
/// sama. Dengan begitu menghapus log/quest cukup menghapus event terkait dan
/// memanggil [recalculateAll] — XP tidak pernah "hilang" atau terhitung ganda.
class XpRepository {
  XpRepository(this._db, {required this.clock});

  final AppDatabase _db;
  final Clock clock;

  static const LevelCalculator _levelCalculator = LevelCalculator.stat();

  /// Stream kondisi 6 stat, urut sesuai [StatKey.values] (untuk Home F2).
  Stream<List<StatProgress>> watchStats() {
    return _db.select(_db.stats).watch().map(_toProgressList);
  }

  /// Snapshot kondisi 6 stat.
  Future<List<StatProgress>> getStats() async {
    final rows = await _db.select(_db.stats).get();
    return _toProgressList(rows);
  }

  /// Snapshot satu stat dari cache `stats`.
  Future<StatProgress> statProgress(StatKey stat) async {
    final row = await (_db.select(
      _db.stats,
    )..where((t) => t.statKey.equals(stat.code))).getSingle();

    return StatProgress(
      statKey: stat,
      totalXp: row.totalXp,
      levelProgress: _levelCalculator.progress(row.totalXp),
    );
  }

  /// XP dari seluruh ledger stat tertentu, pada hari-hari dengan minimal satu
  /// event, urut naik. Dipakai untuk grafik 30 hari (PRD F3-AC2).
  Future<List<StatDayPoint>> xpHistory(StatKey stat, {int days = 30}) async {
    final amount = _db.xpEvents.amount.sum();
    final dayKey = _db.xpEvents.occurredOn;

    final startDay = startOfLocalDay(clock.now())
        .subtract(const Duration(days: 1) * (days - 1));
    final startKey = localDateKey(startDay);

    final query = _db.selectOnly(_db.xpEvents)
      ..addColumns([dayKey, amount])
      ..where(_db.xpEvents.statKey.equals(stat.code))
      ..where(dayKey.isBiggerOrEqualValue(startKey))
      ..groupBy([dayKey]);

    final rows = await query.get();
    final points = [
      for (final row in rows)
        StatDayPoint(
          day: DateTime.tryParse(row.read(dayKey)!) ?? DateTime.now(),
          xp: row.read(amount) ?? 0,
        ),
    ];
    points.sort((a, b) => a.day.compareTo(b.day));
    return points;
  }

  /// Total XP dari seluruh ledger stat tertentu.
  Future<int> totalXp(StatKey stat) {
    return _sum(
      _db.selectOnly(_db.xpEvents)
        ..where(_db.xpEvents.statKey.equals(stat.code)),
    );
  }

  /// XP yang dikreditkan pada [day] (tanggal lokal) untuk [stat], semua sumber.
  Future<int> xpEarnedOn(StatKey stat, DateTime day) {
    final dayKey = localDateKey(day);
    return _sum(
      _db.selectOnly(_db.xpEvents)
        ..where(_db.xpEvents.statKey.equals(stat.code))
        ..where(_db.xpEvents.occurredOn.equals(dayKey)),
    );
  }

  /// Finance XP (+5 catat transaksi) yang sudah dikreditkan pada [day].
  /// Digunakan untuk aturan maks. 1x per hari (PRD F8-AC8).
  Future<int> financeXpEarnedOn(DateTime day) {
    final dayKey = localDateKey(day);
    return _sum(
      _db.selectOnly(_db.xpEvents)
        ..where(_db.xpEvents.statKey.equals(StatKey.wlt.code))
        ..where(_db.xpEvents.sourceType.equals(XpSourceType.finance.code))
        ..where(_db.xpEvents.occurredOn.equals(dayKey)),
    );
  }

  /// XP tabungan yang sudah dikreditkan pada [day].
  /// Digunakan untuk aturan maks. 1x per hari (PRD 7.6).
  Future<int> financeSavingsXpEarnedOn(DateTime day) {
    final dayKey = localDateKey(day);
    return _sum(
      _db.selectOnly(_db.xpEvents)
        ..where(_db.xpEvents.statKey.equals(StatKey.wlt.code))
        ..where(_db.xpEvents.sourceType.equals(XpSourceType.financeSavings.code))
        ..where(_db.xpEvents.occurredOn.equals(dayKey)),
    );
  }

  /// XP [day] yang **terkena daily cap** (PRD 7.4), yaitu semua sumber kecuali
  /// quest. Gunakan hasil ini sebagai `earnedToday` di
  /// `XpCalculator.applyDailyCap`.
  ///
  /// Saat mengedit log, event milik log itu sendiri harus diabaikan agar XP
  /// lama tidak ikut terhitung dua kali.
  Future<int> capRelevantXpEarnedOn(
    StatKey stat,
    DateTime day, {
    XpSourceType? excludeSourceType,
    int? excludeSourceId,
  }) {
    final dayKey = localDateKey(day);
    final exemptCodes = [
      for (final type in XpSourceType.values)
        if (!type.countsTowardsDailyCap) type.code,
    ];
    final query = _db.selectOnly(_db.xpEvents)
      ..where(_db.xpEvents.statKey.equals(stat.code))
      ..where(_db.xpEvents.occurredOn.equals(dayKey))
      ..where(_db.xpEvents.sourceType.isNotIn(exemptCodes));

    if (excludeSourceType != null && excludeSourceId != null) {
      query.where(
        _db.xpEvents.sourceType.isNotValue(excludeSourceType.code) |
            _db.xpEvents.sourceId.isNotValue(excludeSourceId),
      );
    }

    return _sum(query);
  }

  /// Jumlah quest berbeda yang sudah ber-XP pada [day] (PRD 7.5: maks. 5/hari).
  ///
  /// Satu quest menghasilkan dua event (stat terkait + DIS), jadi hitung
  /// `source_id` yang unik.
  Future<int> questCompletionsOn(DateTime day) async {
    final query = _db.selectOnly(_db.xpEvents, distinct: true)
      ..addColumns([_db.xpEvents.sourceId])
      ..where(_db.xpEvents.sourceType.equals(XpSourceType.quest.code))
      ..where(_db.xpEvents.occurredOn.equals(localDateKey(day)));

    final rows = await query.get();
    return rows.length;
  }

  /// Mencatat satu perubahan XP dan memperbarui cache.
  ///
  /// [occurredAt] boleh diisi untuk aktivitas hari sebelumnya (PRD F4-AC6);
  /// default-nya waktu sekarang. Tanggal yang disimpan mengikuti zona lokal.
  /// Mengembalikan kondisi stat setelah perubahan (berguna untuk mendeteksi
  /// level-up di UI).
  Future<StatProgress> award({
    required StatKey stat,
    required int amount,
    required XpSourceType sourceType,
    int? sourceId,
    DateTime? occurredAt,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'harus > 0');
    }

    final occurred = occurredAt ?? clock.now();
    final createdAt = clock.now().toUtc();
    late StatProgress result;

    await _db.transaction(() async {
      await _db
          .into(_db.xpEvents)
          .insert(
            XpEventsCompanion.insert(
              statKey: stat.code,
              amount: amount,
              sourceType: sourceType.code,
              sourceId: Value(sourceId),
              occurredOn: localDateKey(occurred),
              createdAt: createdAt,
            ),
          );
      result = await _recalculateStat(stat);
    });

    return result;
  }

  /// Menghapus seluruh event milik satu sumber (misalnya log aktivitas yang
  /// dihapus) lalu menghitung ulang cache stat yang terdampak.
  Future<void> removeBySource(XpSourceType sourceType, int sourceId) async {
    await _db.transaction(() async {
      final affectedQuery = _db.selectOnly(_db.xpEvents, distinct: true)
        ..addColumns([_db.xpEvents.statKey])
        ..where(_db.xpEvents.sourceType.equals(sourceType.code))
        ..where(_db.xpEvents.sourceId.equals(sourceId));

      final affected = {
        for (final row in await affectedQuery.get())
          row.read(_db.xpEvents.statKey)!,
      };

      await (_db.delete(_db.xpEvents)
            ..where((t) => t.sourceType.equals(sourceType.code))
            ..where((t) => t.sourceId.equals(sourceId)))
          .go();

      for (final code in affected) {
        await _recalculateStat(StatKey.fromCode(code));
      }
    });
  }

  /// Menghitung ulang seluruh cache dari ledger. Aman dipanggil kapan pun
  /// (misalnya setelah restore backup).
  Future<void> recalculateAll() async {
    await _db.transaction(() async {
      for (final stat in StatKey.values) {
        await _recalculateStat(stat);
      }
    });
  }

  Future<StatProgress> _recalculateStat(StatKey stat) async {
    final total = await _sum(
      _db.selectOnly(_db.xpEvents)
        ..where(_db.xpEvents.statKey.equals(stat.code)),
    );
    final progress = _levelCalculator.progress(total);

    await (_db.update(
      _db.stats,
    )..where((t) => t.statKey.equals(stat.code))).write(
      StatsCompanion(totalXp: Value(total), level: Value(progress.level)),
    );

    return StatProgress(statKey: stat, totalXp: total, levelProgress: progress);
  }

  Future<int> _sum(JoinedSelectStatement<HasResultSet, dynamic> query) async {
    final sum = _db.xpEvents.amount.sum();
    query.addColumns([sum]);
    final row = await query.getSingle();
    return row.read(sum) ?? 0;
  }

  List<StatProgress> _toProgressList(List<Stat> rows) {
    final xpByKey = {for (final row in rows) row.statKey: row.totalXp};
    return [
      for (final stat in StatKey.values)
        StatProgress(
          statKey: stat,
          totalXp: xpByKey[stat.code] ?? 0,
          levelProgress: _levelCalculator.progress(xpByKey[stat.code] ?? 0),
        ),
    ];
  }
}
