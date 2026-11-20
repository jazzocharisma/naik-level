import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/default_activity_categories.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:path/path.dart' as p;

/// Version-only user for building a database file outside [AppDatabase].
class _SchemaUser extends QueryExecutorUser {
  _SchemaUser(this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schemaVersion bernilai 6', () {
    expect(db.schemaVersion, 6);
  });

  test('database baru berisi 6 stat, Level 1, 0 XP', () async {
    final rows = await db.select(db.stats).get();

    expect(rows.map((r) => r.statKey).toSet(), {
      for (final s in StatKey.values) s.code,
    });
    expect(rows.every((r) => r.level == 1 && r.totalXp == 0), isTrue);
  });

  test('database baru berisi seluruh kategori aktivitas bawaan', () async {
    final rows = await db.select(db.activityCategories).get();

    expect(rows, hasLength(defaultActivityCategories.length));
    expect(rows.every((r) => r.isCustom == false), isTrue);
    expect(await db.select(db.activityLogs).get(), isEmpty);
  });

  test('menyimpan dan membaca karakter', () async {
    final id = await db
        .into(db.playerCharacters)
        .insert(
          PlayerCharactersCompanion.insert(
            name: 'Raka',
            avatarId: 2,
            createdAt: DateTime.utc(2026, 10, 6),
          ),
        );

    final row = await (db.select(
      db.playerCharacters,
    )..where((t) => t.id.equals(id))).getSingle();

    expect(row.name, 'Raka');
    expect(row.avatarId, 2);
  });

  test('ledger xp_events bisa dijumlahkan per stat', () async {
    Future<void> add(String stat, int amount) {
      return db
          .into(db.xpEvents)
          .insert(
            XpEventsCompanion.insert(
              statKey: stat,
              amount: amount,
              sourceType: 'activity',
              occurredOn: '2026-10-06',
              createdAt: DateTime.utc(2026, 10, 6),
            ),
          );
    }

    await add('STR', 20);
    await add('STR', 10);
    await add('INT', 99);

    final sum = db.xpEvents.amount.sum();
    final query = db.selectOnly(db.xpEvents)
      ..addColumns([sum])
      ..where(db.xpEvents.statKey.equals('STR'));

    expect((await query.getSingle()).read(sum), 30);
  });

  test('foreign key menolak xp_events untuk stat yang tidak ada', () async {
    final insert = db
        .into(db.xpEvents)
        .insert(
          XpEventsCompanion.insert(
            statKey: 'XXX',
            amount: 5,
            sourceType: 'activity',
            occurredOn: '2026-10-06',
            createdAt: DateTime.utc(2026, 10, 6),
          ),
        );

    await expectLater(insert, throwsA(anything));
  });

  test('settings: insert lalu update (upsert) pada key yang sama', () async {
    Future<void> put(String key, String value) {
      return db
          .into(db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(key: key, value: value),
          );
    }

    await put('theme', 'dark');
    await put('theme', 'light');

    final rows = await db.select(db.settings).get();
    expect(rows, hasLength(1));
    expect(rows.single.value, 'light');
  });

  test('migrasi v1 -> v2 membuat tabel aktivitas dan kategori', () async {
    final dir = await Directory.systemTemp.createTemp('naik_level_migrasi');
    final file = File(p.join(dir.path, 'db.sqlite'));

    try {
      // Bangun database ber-skema v1 persis seperti versi rilis sebelumnya.
      final raw = NativeDatabase(file);
      await raw.ensureOpen(_SchemaUser(1));
      await raw.runCustom(
        'CREATE TABLE characters (id INTEGER PRIMARY KEY AUTOINCREMENT NOT '
        'NULL, name TEXT NOT NULL, avatar_id INTEGER NOT NULL, created_at '
        'INTEGER NOT NULL)',
      );
      await raw.runCustom(
        'CREATE TABLE stats (stat_key TEXT NOT NULL, total_xp INTEGER NOT '
        'NULL DEFAULT 0, level INTEGER NOT NULL DEFAULT 1, PRIMARY KEY '
        '(stat_key))',
      );
      await raw.runCustom(
        'CREATE TABLE xp_events (id INTEGER PRIMARY KEY AUTOINCREMENT NOT '
        'NULL, stat_key TEXT NOT NULL REFERENCES stats (stat_key), amount '
        'INTEGER NOT NULL, source_type TEXT NOT NULL, source_id INTEGER '
        'NULL, occurred_on TEXT NOT NULL, created_at INTEGER NOT NULL)',
      );
      await raw.runCustom(
        'CREATE TABLE settings ("key" TEXT NOT NULL, value TEXT NOT NULL, '
        'PRIMARY KEY ("key"))',
      );
      await raw.runCustom('PRAGMA user_version = 1');
      await raw.close();

      final upgraded = AppDatabase(NativeDatabase(file));
      try {
        final categories = await upgraded
            .select(upgraded.activityCategories)
            .get();
        expect(categories, hasLength(defaultActivityCategories.length));
        expect(await upgraded.select(upgraded.activityLogs).get(), isEmpty);
      } finally {
        await upgraded.close();
      }
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
