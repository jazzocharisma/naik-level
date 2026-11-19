import 'package:drift/drift.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/activity_window.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/activity_category.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/activity_log_result.dart';
import 'package:naik_level/domain/entities/activity_xp_preview.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';
import 'package:naik_level/domain/xp_calculator.dart';

/// Membaca kategori dan mencatat log aktivitas (PRD F4).
///
/// Menyimpan log selalu berarti menulis satu event `xp_events` dengan
/// `source_type = activity` dan `source_id = activity_logs.id` (PRD 7.8), lalu
/// menghitung ulang cache stat. Menghapus log menghapus event tersebut.
class ActivityRepository {
  ActivityRepository(
    this._db, {
    required this.xpRepository,
    required this.clock,
  });

  static const int maxNoteLength = 200;
  static const int maxDurationMinutes = 24 * 60;

  static const XpCalculator _xpCalculator = XpCalculator();

  final AppDatabase _db;
  final XpRepository xpRepository;
  final Clock clock;

  Stream<List<ActivityCategory>> watchCategories() {
    return (_db.select(_db.activityCategories)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch()
        .map((rows) => [for (final row in rows) _toCategory(row)]);
  }

  Future<List<ActivityCategory>> getCategories() async {
    final rows = await (_db.select(
      _db.activityCategories,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    return [for (final row in rows) _toCategory(row)];
  }

  Future<ActivityCategory?> getCategory(int id) async {
    final row = await (_db.select(
      _db.activityCategories,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toCategory(row);
  }

  /// Log aktivitas terbaru lebih dulu. [day] memfilter satu hari lokal,
  /// [stat] memfilter berdasarkan stat kategorinya (PRD F4-AC7).
  Stream<List<ActivityLog>> watchLogs({DateTime? day, StatKey? stat}) {
    final query = _db.select(_db.activityLogs).join([
      innerJoin(
        _db.activityCategories,
        _db.activityCategories.id.equalsExp(_db.activityLogs.categoryId),
      ),
    ]);

    if (day != null) {
      final start = startOfLocalDay(day);
      final end = DateTime(start.year, start.month, start.day + 1);
      query.where(
        _db.activityLogs.loggedAt.isBiggerOrEqualValue(start.toUtc()) &
            _db.activityLogs.loggedAt.isSmallerThanValue(end.toUtc()),
      );
    }
    if (stat != null) {
      query.where(_db.activityCategories.statKey.equals(stat.code));
    }
    query.orderBy([OrderingTerm.desc(_db.activityLogs.loggedAt)]);

    return query.watch().map(
      (rows) => [
        for (final row in rows) _toLog(row.readTable(_db.activityLogs)),
      ],
    );
  }

  /// Preview XP tanpa menulis apa pun (PRD F4-AC2).
  ///
  /// [excludeLogId] dipakai saat mengedit log supaya XP log lama tidak ikut
  /// dihitung sebagai XP yang sudah didapat hari itu.
  Future<ActivityXpPreview> preview({
    required int categoryId,
    required int durationMinutes,
    required Difficulty difficulty,
    DateTime? loggedAt,
    int streakDays = 0,
    int? excludeLogId,
  }) async {
    final category = await _requireCategory(categoryId);
    _validateDuration(durationMinutes);

    final when = loggedAt ?? clock.now();
    final earnedToday = await xpRepository.capRelevantXpEarnedOn(
      category.stat,
      when,
      excludeSourceType: excludeLogId == null ? null : XpSourceType.activity,
      excludeSourceId: excludeLogId,
    );

    return _preview(
      category: category,
      durationMinutes: durationMinutes,
      difficulty: difficulty,
      streakDays: streakDays,
      earnedToday: earnedToday,
    );
  }

  /// Mencatat aktivitas: menulis log, mengkreditkan XP (setelah daily cap),
  /// lalu memperbarui cache stat dalam satu transaksi.
  ///
  /// [loggedAt] boleh mundur maksimal [ActivityWindow.maxDaysBack] hari
  /// (PRD F4-AC6). Hasilnya memuat kondisi stat sebelum/sesudah agar UI bisa
  /// menampilkan animasi +XP dan level-up (PRD F4-AC3).
  Future<ActivityLogResult> create({
    required int categoryId,
    required int durationMinutes,
    required Difficulty difficulty,
    String? note,
    DateTime? loggedAt,
    int streakDays = 0,
  }) async {
    final category = await _requireCategory(categoryId);
    _validateDuration(durationMinutes);

    final now = clock.now();
    final when = loggedAt ?? now;
    if (!ActivityWindow.isAllowed(loggedAt: when, now: now)) {
      throw ArgumentError.value(
        when,
        'loggedAt',
        'hanya boleh hari ini atau maksimal '
            '${ActivityWindow.maxDaysBack} hari ke belakang',
      );
    }

    final trimmedNote = _normalizeNote(note);
    final createdAt = now.toUtc();

    late ActivityLogResult result;

    await _db.transaction(() async {
      final before = await xpRepository.statProgress(category.stat);
      final earnedToday = await xpRepository.capRelevantXpEarnedOn(
        category.stat,
        when,
      );
      final preview = _preview(
        category: category,
        durationMinutes: durationMinutes,
        difficulty: difficulty,
        streakDays: streakDays,
        earnedToday: earnedToday,
      );

      final id = await _db
          .into(_db.activityLogs)
          .insert(
            ActivityLogsCompanion.insert(
              categoryId: categoryId,
              durationMin: durationMinutes,
              difficulty: difficulty.code,
              note: Value(trimmedNote),
              loggedAt: when.toUtc(),
              createdAt: createdAt,
              xpEarned: Value(preview.cappedXp),
            ),
          );

      final after = preview.cappedXp > 0
          ? await xpRepository.award(
              stat: category.stat,
              amount: preview.cappedXp,
              sourceType: XpSourceType.activity,
              sourceId: id,
              occurredAt: when,
            )
          : before;

      result = ActivityLogResult(
        log: ActivityLog(
          id: id,
          categoryId: categoryId,
          durationMinutes: durationMinutes,
          difficulty: difficulty,
          note: trimmedNote,
          loggedAt: when.toUtc(),
          xpEarned: preview.cappedXp,
        ),
        before: before,
        after: after,
      );
    });

    return result;
  }

  /// Memperbarui log yang sudah ada (PRD F4-AC5).
  ///
  /// XP lama dihapus dari ledger lebih dulu, lalu XP baru dihitung memakai
  /// daily cap pada tanggal log tersebut supaya log ini tidak terhitung dua
  /// kali. Tanggal lama boleh dipertahankan walau sudah lewat jendela
  /// backdate; hanya tanggal yang **diubah** yang dibatasi [ActivityWindow].
  Future<ActivityLog> update({
    required int id,
    required int categoryId,
    required int durationMinutes,
    required Difficulty difficulty,
    String? note,
    DateTime? loggedAt,
    int streakDays = 0,
  }) async {
    final existing = await _getLog(id);
    final category = await _requireCategory(categoryId);
    _validateDuration(durationMinutes);

    final now = clock.now();
    final when = loggedAt ?? existing.loggedAt.toLocal();
    final dateChanged = localDateKey(when) != localDateKey(existing.loggedAt);
    if (dateChanged && !ActivityWindow.isAllowed(loggedAt: when, now: now)) {
      throw ArgumentError.value(
        when,
        'loggedAt',
        'hanya boleh hari ini atau maksimal '
            '${ActivityWindow.maxDaysBack} hari ke belakang',
      );
    }

    final trimmedNote = _normalizeNote(note);
    late ActivityLog updated;

    await _db.transaction(() async {
      // Hapus XP lama (sekaligus menghitung ulang cache stat lama).
      await xpRepository.removeBySource(XpSourceType.activity, id);

      final earnedToday = await xpRepository.capRelevantXpEarnedOn(
        category.stat,
        when,
      );
      final preview = _preview(
        category: category,
        durationMinutes: durationMinutes,
        difficulty: difficulty,
        streakDays: streakDays,
        earnedToday: earnedToday,
      );

      await (_db.update(_db.activityLogs)..where((t) => t.id.equals(id))).write(
        ActivityLogsCompanion(
          categoryId: Value(categoryId),
          durationMin: Value(durationMinutes),
          difficulty: Value(difficulty.code),
          note: Value(trimmedNote),
          loggedAt: Value(when.toUtc()),
          xpEarned: Value(preview.cappedXp),
        ),
      );

      if (preview.cappedXp > 0) {
        await xpRepository.award(
          stat: category.stat,
          amount: preview.cappedXp,
          sourceType: XpSourceType.activity,
          sourceId: id,
          occurredAt: when,
        );
      }

      updated = ActivityLog(
        id: id,
        categoryId: categoryId,
        durationMinutes: durationMinutes,
        difficulty: difficulty,
        note: trimmedNote,
        loggedAt: when.toUtc(),
        xpEarned: preview.cappedXp,
      );
    });

    return updated;
  }

  /// Menghapus log beserta XP-nya lalu menghitung ulang cache stat
  /// (PRD F4-AC5, 7.8).
  Future<void> delete(int id) async {
    await _db.transaction(() async {
      await xpRepository.removeBySource(XpSourceType.activity, id);
      await (_db.delete(_db.activityLogs)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<ActivityLog> _getLog(int id) async {
    final row = await (_db.select(
      _db.activityLogs,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw ArgumentError.value(id, 'id', 'log aktivitas tidak ditemukan');
    }
    return _toLog(row);
  }

  ActivityXpPreview _preview({
    required ActivityCategory category,
    required int durationMinutes,
    required Difficulty difficulty,
    required int streakDays,
    required int earnedToday,
  }) {
    return _xpCalculator.activityPreview(
      durationMinutes: durationMinutes,
      categoryRate: category.xpRate,
      difficulty: difficulty,
      streakDays: streakDays,
      earnedToday: earnedToday,
    );
  }

  Future<ActivityCategory> _requireCategory(int categoryId) async {
    final category = await getCategory(categoryId);
    if (category == null) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'kategori tidak ditemukan',
      );
    }
    return category;
  }

  void _validateDuration(int durationMinutes) {
    if (durationMinutes <= 0 || durationMinutes > maxDurationMinutes) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'harus 1..$maxDurationMinutes menit',
      );
    }
  }

  String? _normalizeNote(String? note) {
    final trimmed = note?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length > maxNoteLength) {
      throw ArgumentError.value(
        note,
        'note',
        'catatan maksimal $maxNoteLength karakter',
      );
    }
    return trimmed;
  }

  ActivityCategory _toCategory(ActivityCategoryRow row) {
    return ActivityCategory(
      id: row.id,
      name: row.name,
      stat: StatKey.fromCode(row.statKey),
      xpRate: row.xpRate,
      icon: row.icon,
      isCustom: row.isCustom,
    );
  }

  ActivityLog _toLog(ActivityLogRow row) {
    return ActivityLog(
      id: row.id,
      categoryId: row.categoryId,
      durationMinutes: row.durationMin,
      difficulty: Difficulty.fromCode(row.difficulty),
      note: row.note,
      loggedAt: row.loggedAt,
      xpEarned: row.xpEarned,
    );
  }
}
