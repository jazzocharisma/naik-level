import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/backup_repository.dart';

void main() {
  late AppDatabase db;
  late BackupRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BackupRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('BackupRepository - Round-trip Export & Import (PRD F14)', () {
    test('ekspor data default menghasilkan JSON skema v1 yang valid',
        () async {
      final json = await repo.exportToJson();

      expect(json['schemaVersion'], 1);
      expect(json['exportedAt'], isNotNull);
      expect(json['stats'], isNotEmpty);
      expect(json['activityCategories'], isNotEmpty);
      expect(json['wallets'], isNotEmpty);
      expect(json['moneyCategories'], isNotEmpty);
    });

    test(
        'round-trip: insert custom data -> export -> clear -> import -> pulih identik',
        () async {
      final now = DateTime(2026, 11, 20, 10, 0);

      // 1. Insert data karakter
      await db.into(db.playerCharacters).insert(
            PlayerCharactersCompanion.insert(
              name: 'Hero Test',
              avatarId: 3,
              createdAt: now,
            ),
          );

      // 2. Insert transaksi manual
      final walletId = (await db.select(db.wallets).get()).first.id;
      final categoryId = (await db.select(db.moneyCategories).get()).first.id;

      await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              kind: 'expense',
              amount: 50000,
              categoryId: categoryId,
              walletId: walletId,
              occurredAt: now,
              createdAt: now,
              note: const Value('Beli kopi'),
            ),
          );

      // 3. Export ke JSON
      final exportedJson = await repo.exportToJson();

      // 4. Clear all data
      await repo.clearAllData();

      // Verifikasi bersih
      expect(await db.select(db.playerCharacters).get(), isEmpty);
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(await db.select(db.stats).get(), isEmpty);

      // 5. Impor kembali menggunakan restoreFromJson
      await repo.restoreFromJson(exportedJson);

      // 6. Verifikasi data kembali utuh
      final restoredCharacters = await db.select(db.playerCharacters).get();
      expect(restoredCharacters.length, 1);
      expect(restoredCharacters.first.name, 'Hero Test');
      expect(restoredCharacters.first.avatarId, 3);

      final restoredTransactions = await db.select(db.transactions).get();
      expect(restoredTransactions.length, 1);
      expect(restoredTransactions.first.amount, 50000);
      expect(restoredTransactions.first.note, 'Beli kopi');

      final restoredStats = await db.select(db.stats).get();
      expect(restoredStats, isNotEmpty);
    });
  });
}
