import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/character_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/character_profile.dart';

class _FixedClock implements Clock {
  _FixedClock(this._current);

  final DateTime _current;

  @override
  DateTime now() => _current;
}

void main() {
  late AppDatabase db;
  late CharacterRepository repo;

  final now = DateTime.utc(2026, 11, 20, 10);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = CharacterRepository(db, clock: _FixedClock(now));
  });

  tearDown(() async {
    await db.close();
  });

  test('null saat belum ada karakter', () async {
    expect(await repo.getCharacter(), isNull);
  });

  test('save menyimpan karakter dan men-trim nama', () async {
    final character = await repo.save(name: '  Raka  ', avatarId: 3);

    expect(character.name, 'Raka');
    expect(character.avatarId, 3);
    expect(character.id, greaterThan(0));
    expect(character.createdAt, now);

    final rows = await db.select(db.playerCharacters).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Raka');
    expect(rows.single.avatarId, 3);
  });

  test('save kedua memperbarui baris yang sama (tidak duplikat)', () async {
    final first = await repo.save(name: 'Raka', avatarId: 1);
    final second = await repo.save(name: 'Raka Baru', avatarId: 6);

    expect(second.id, first.id);
    expect(second.name, 'Raka Baru');
    expect(second.avatarId, 6);

    final rows = await db.select(db.playerCharacters).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Raka Baru');
    expect(rows.single.avatarId, 6);
  });

  test('nama kosong atau terlalu panjang ditolak', () async {
    await expectLater(repo.save(name: '   ', avatarId: 1), throwsArgumentError);
    await expectLater(
      repo.save(name: 'a' * 31, avatarId: 1),
      throwsArgumentError,
    );
    expect(await db.select(db.playerCharacters).get(), isEmpty);
  });

  test('avatarId harus >= 1', () async {
    await expectLater(
      repo.save(name: 'Raka', avatarId: 0),
      throwsArgumentError,
    );
  });

  test('watchCharacter memancarkan karakter terbaru', () async {
    final expectation = expectLater(
      repo.watchCharacter(),
      emitsThrough(
        predicate<CharacterProfile?>((character) => character?.name == 'Raka'),
      ),
    );

    await repo.save(name: 'Raka', avatarId: 2);
    await expectation;
  });
}
