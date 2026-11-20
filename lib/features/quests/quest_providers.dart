import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/repositories/quest_repository_provider.dart';
import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/quests/quest_calculator.dart';

/// Ringkasan quest harian untuk kartu di Home.
typedef QuestDaySummary = ({int done, int total});

/// Berapa quest harian yang sudah/belum selesai hari ini.
final dailyQuestSummaryProvider = FutureProvider<QuestDaySummary>((ref) async {
  final quests = await ref.watch(questProvider.future);
  final now = ref.watch(clockProvider).now();
  const calculator = QuestCalculator();

  final dailies = quests.where((q) => q.questType == QuestType.daily);
  return (
    done: dailies.where((q) => !calculator.isDue(q, now)).length,
    total: dailies.length,
  );
});
