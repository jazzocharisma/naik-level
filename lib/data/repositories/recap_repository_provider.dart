import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/recap_repository.dart';
import 'package:naik_level/domain/clock.dart';

final recapRepositoryProvider = Provider<RecapRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return RecapRepository(db, clock: const SystemClock());
});
