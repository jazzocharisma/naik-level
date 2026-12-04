import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/achievement_repository.dart';

final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  return AchievementRepository(ref.watch(appDatabaseProvider));
});
