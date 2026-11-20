import 'package:drift/drift.dart';

/// Tabel `streak_states` (PRD F9): **single-row** (hanya id = 0).

/// Tabel `characters` (PRD bagian 8). Nama kelas dibuat unik agar tidak
/// bentrok dengan `Characters` milik package characters di Flutter.
@DataClassName('PlayerCharacter')
class PlayerCharacters extends Table {
  @override
  String get tableName => 'characters';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30)();
  IntColumn get avatarId => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Cache XP/level per stat. Sumber kebenaran tetap ledger `xp_events`.
class Stats extends Table {
  TextColumn get statKey => text()();
  IntColumn get totalXp => integer().withDefault(const Constant(0))();
  IntColumn get level => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {statKey};
}

/// Ledger XP (PRD 7.8): setiap perubahan XP adalah satu baris di sini.
@TableIndex(name: 'xp_events_stat_day', columns: {#statKey, #occurredOn})
class XpEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get statKey => text().references(Stats, #statKey)();
  IntColumn get amount => integer()();

  /// activity | quest | achievement | finance | streak
  TextColumn get sourceType => text()();
  IntColumn get sourceId => integer().nullable()();

  /// Tanggal lokal format `yyyy-MM-dd` (dipakai untuk daily cap & streak).
  TextColumn get occurredOn => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Kategori aktivitas (PRD 8). `icon` menyimpan **kunci** ikon (mis. `gym`),
/// bukan codepoint, agar tidak bergantung pada tree-shaking ikon Flutter.
@DataClassName('ActivityCategoryRow')
class ActivityCategories extends Table {
  @override
  String get tableName => 'activity_categories';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get statKey => text().references(Stats, #statKey)();
  RealColumn get xpRate => real()();
  TextColumn get icon => text()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
}

/// Log aktivitas yang dicatat pengguna (PRD F4).
@DataClassName('ActivityLogRow')
class ActivityLogs extends Table {
  @override
  String get tableName => 'activity_logs';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(ActivityCategories, #id)();
  IntColumn get durationMin => integer()();

  /// easy | normal | hard
  TextColumn get difficulty => text()();
  TextColumn get note => text().nullable()();

  /// Instan UTC waktu aktivitas terjadi.
  DateTimeColumn get loggedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  /// XP yang benar-benar dikreditkan saat log dibuat (setelah daily cap).
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Streak pemain (PRD F9): state utama berimbang. Hanya satu baris (id = 0).
class StreakState extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  IntColumn get currentDays => integer().withDefault(const Constant(0))();

  /// Tanggal aktivitas terakhir (UTC).
  DateTimeColumn get lastRecordedDate => dateTime().nullable()();
  IntColumn get unusedFreezes => integer().withDefault(const Constant(0))();
  IntColumn get lastFreezeWeek => integer().withDefault(const Constant(0))();
}
