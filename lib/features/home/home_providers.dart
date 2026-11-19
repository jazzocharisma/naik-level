import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/character_status.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';

/// Stream 6 stat dari ledger XP (cache `stats`).
final statsProvider = StreamProvider<List<StatProgress>>((ref) {
  return ref.watch(xpRepositoryProvider).watchStats();
});

/// Ringkasan global (XP total, level, title) yang diturunkan dari 6 stat.
final characterStatusProvider = Provider<AsyncValue<CharacterStatus>>((ref) {
  return ref.watch(statsProvider).whenData(CharacterStatus.fromStats);
});
