import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/weekly_challenge_repository.dart';

final weeklyChallengeRepositoryProvider = Provider<WeeklyChallengeRepository>(
  (ref) {
    return WeeklyChallengeRepository(
      ref.watch(appDatabaseProvider),
      clock: ref.watch(clockProvider),
    );
  },
);