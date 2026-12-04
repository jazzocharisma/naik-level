import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/entities/activity_category.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(
    ref.watch(appDatabaseProvider),
    xpRepository: ref.watch(xpRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

/// Kategori aktivitas (bawaan + custom) untuk form log.
final activityCategoriesProvider = StreamProvider<List<ActivityCategory>>((
  ref,
) {
  return ref.watch(activityRepositoryProvider).watchCategories();
});
