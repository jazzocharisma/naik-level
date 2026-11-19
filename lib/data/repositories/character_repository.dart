import 'package:drift/drift.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/character_profile.dart';

/// Menyimpan satu karakter pemain (PRD F1-AC4).
///
/// Database hanya boleh berisi satu baris `characters`. [save] melakukan
/// upsert: baris pertama diperbarui bila sudah ada, jika belum dibuat baru.
class CharacterRepository {
  CharacterRepository(this._db, {required this.clock});

  static const int maxNameLength = 30;

  final AppDatabase _db;
  final Clock clock;

  Stream<CharacterProfile?> watchCharacter() {
    return _firstCharacterQuery().watchSingleOrNull().map(
      (row) => row == null ? null : _toEntity(row),
    );
  }

  Future<CharacterProfile?> getCharacter() async {
    final row = await _firstCharacterQuery().getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  /// Membuat atau memperbarui karakter. Nama di-trim dan divalidasi.
  Future<CharacterProfile> save({
    required String name,
    required int avatarId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'nama tidak boleh kosong');
    }
    if (trimmed.length > maxNameLength) {
      throw ArgumentError.value(
        name,
        'name',
        'nama maksimal $maxNameLength karakter',
      );
    }
    if (avatarId < 1) {
      throw ArgumentError.value(avatarId, 'avatarId', 'harus >= 1');
    }

    final existing = await getCharacter();
    if (existing == null) {
      final createdAt = clock.now().toUtc();
      final id = await _db
          .into(_db.playerCharacters)
          .insert(
            PlayerCharactersCompanion.insert(
              name: trimmed,
              avatarId: avatarId,
              createdAt: createdAt,
            ),
          );
      return CharacterProfile(
        id: id,
        name: trimmed,
        avatarId: avatarId,
        createdAt: createdAt,
      );
    }

    await (_db.update(
      _db.playerCharacters,
    )..where((t) => t.id.equals(existing.id))).write(
      PlayerCharactersCompanion(
        name: Value(trimmed),
        avatarId: Value(avatarId),
      ),
    );

    return existing.copyWith(name: trimmed, avatarId: avatarId);
  }

  SimpleSelectStatement<$PlayerCharactersTable, PlayerCharacter>
  _firstCharacterQuery() {
    return _db.select(_db.playerCharacters)
      ..orderBy([(t) => OrderingTerm.asc(t.id)])
      ..limit(1);
  }

  CharacterProfile _toEntity(PlayerCharacter row) {
    return CharacterProfile(
      id: row.id,
      name: row.name,
      avatarId: row.avatarId,
      createdAt: row.createdAt,
    );
  }
}
