import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/character_repository.dart';
import 'package:naik_level/domain/entities/character_profile.dart';

final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  return CharacterRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  );
});

/// Karakter aktif, `null` bila onboarding belum selesai.
final characterProvider = StreamProvider<CharacterProfile?>((ref) {
  return ref.watch(characterRepositoryProvider).watchCharacter();
});
