import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/quest_repository.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/entities/quest.dart';

final questRepositoryProvider = Provider<QuestRepository>((ref) {
  return QuestRepository(
    ref.watch(appDatabaseProvider),
    xpRepository: ref.watch(xpRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
});

/// Daftar quests (PRD F6) — snapshot, tidak reaktif vs perubahan `doneOn`.
final questProvider = FutureProvider<List<Quest>>((ref) {
  return ref.watch(questRepositoryProvider).getQuests();
});

/// Substeps quest (family, by id — PRD F6-AC4).
final questStepsProvider = FutureProvider.family<List<QuestStep>, int>((
  ref,
  id,
) {
  return ref.watch(questRepositoryProvider).getSteps(id);
});

/// Persentase steps selesai (family, by quest id).
final questStepProgressProvider = FutureProvider.family<double, int>((
  ref,
  id,
) async {
  final quest = await ref.watch(questRepositoryProvider).getQuest(id);
  if (quest == null) {
    return 0;
  }
  return ref.watch(questRepositoryProvider).stepProgress(quest);
});
