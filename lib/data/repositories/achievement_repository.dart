import 'package:drift/drift.dart';
import '../db/app_database.dart';

/// Repository untuk menyimpan dan mengambil pencapaian (PRD F7).
class AchievementRepository {
  final AppDatabase _db;

  const AchievementRepository(this._db);

  /// Mendapatkan semua ID achievement yang sudah dibuka.
  Future<List<String>> getUnlockedIds() async {
    final rows = await _db.select(_db.achievementUnlocks).get();
    return rows.map((r) => r.achievementId).toList();
  }

  /// Membuka achievement baru. Menggunakan insertOrIgnore agar aman bila
  /// dipanggil dua kali untuk ID yang sama.
  Future<void> unlock(String id) async {
    await _db.into(_db.achievementUnlocks).insert(
          AchievementUnlocksCompanion.insert(
            achievementId: id,
            unlockedAt: DateTime.now().toUtc(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}
