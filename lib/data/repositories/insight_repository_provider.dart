import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/insight_repository.dart';
import 'package:naik_level/domain/clock.dart';

final insightRepositoryProvider = Provider<InsightRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return InsightRepository(db, clock: const SystemClock());
});
