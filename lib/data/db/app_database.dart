import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:naik_level/data/db/tables.dart';
import 'package:naik_level/domain/default_activity_categories.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    PlayerCharacters,
    Stats,
    XpEvents,
    ActivityCategories,
    ActivityLogs,
    Settings,
    StreakState,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Untuk test: berikan executor in-memory.
  AppDatabase(super.e);

  /// Database produksi (file SQLite di penyimpanan aplikasi).
  AppDatabase.defaults() : super(driftDatabase(name: 'naik_level'));

  /// Naikkan angka ini setiap skema berubah, lalu tulis migrasinya.
  /// v1: karakter, stats, ledger XP, settings.
  /// v2: kategori & log aktivitas (F4).
  /// v3: streak state (F9).
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // Semua stat mulai Level 1 dengan 0 XP (PRD F1-AC2).
      await batch((b) {
        b.insertAll(stats, [
          for (final stat in StatKey.values)
            StatsCompanion.insert(statKey: stat.code),
        ]);
      });
      await _seedActivityCategories();
      // Streak awal kosong.
      await into(streakState).insert(StreakStateCompanion.insert());
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(activityCategories);
        await m.createTable(activityLogs);
        await _seedActivityCategories();
      }
      if (from < 3) {
        await m.createTable(streakState);
        await into(streakState).insert(StreakStateCompanion.insert());
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Kategori bawaan hanya diisi bila tabel masih kosong, sehingga aman
  /// dipanggil pada database baru maupun hasil migrasi.
  Future<void> _seedActivityCategories() async {
    final existing = await activityCategories.count().getSingle();
    if (existing > 0) {
      return;
    }

    await batch((b) {
      b.insertAll(activityCategories, [
        for (final category in defaultActivityCategories)
          ActivityCategoriesCompanion.insert(
            name: category.name,
            statKey: category.stat.code,
            xpRate: category.xpRate,
            icon: category.icon,
          ),
      ]);
    });
  }
}
