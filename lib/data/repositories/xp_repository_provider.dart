import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';

final xpRepositoryProvider = Provider<XpRepository>((ref) {
  return XpRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  );
});
