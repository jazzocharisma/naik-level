import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/streak_repository.dart';

final streakRepositoryProvider = Provider<StreakRepository>((ref) {
  return StreakRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  );
});
