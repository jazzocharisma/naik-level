import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/repositories/insight_repository_provider.dart';
import 'package:naik_level/domain/insight_engine.dart';

/// Provider insight aktif untuk ditampilkan di Home & Recap (PRD F12).
final activeInsightsProvider = FutureProvider<List<Insight>>((ref) async {
  final repo = ref.watch(insightRepositoryProvider);
  return repo.evaluateAndMarkSeen();
});
