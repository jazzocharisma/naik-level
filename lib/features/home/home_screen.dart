import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/character_repository_provider.dart';
import 'package:naik_level/domain/character_status.dart';
import 'package:naik_level/features/activity/widgets/activity_log_sheet.dart';
import 'package:naik_level/features/activity/widgets/level_up_dialog.dart';
import 'package:naik_level/features/activity/widgets/xp_gain_overlay.dart';
import 'package:naik_level/features/home/home_providers.dart';
import 'package:naik_level/features/home/widgets/class_change_dialog.dart';
import 'package:naik_level/features/home/widgets/hero_card.dart';
import 'package:naik_level/features/home/widgets/stat_list_card.dart';
import 'package:naik_level/features/home/widgets/stats_radar_card.dart';
import 'package:naik_level/features/home/widgets/streak_quest_row.dart';
import 'package:naik_level/features/home/widgets/weekly_challenge_card.dart';
import 'package:naik_level/features/insights/insight_providers.dart';
import 'package:naik_level/features/insights/widgets/insight_card.dart';

/// Status screen (PRD F2).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openActivityForm(BuildContext context) async {
    final result = await showActivityLogSheet(context);
    if (result == null || !context.mounted) {
      return;
    }

    if (result.xpEarned <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Aktivitas tercatat • daily cap tercapai, 0 XP'),
          ),
        );
      return;
    }

    final stat = result.before.statKey;
    await XpGainOverlay.show(
      context,
      amount: result.xpEarned,
      statCode: stat.code,
      color: colorForStat(stat),
    );
    if (!context.mounted) {
      return;
    }

    if (result.leveledUp) {
      await showLevelUpDialog(
        context,
        before: result.before,
        after: result.after,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);
    final status = ref.watch(characterStatusProvider);

    // F11: Popup on class change
    ref.listen<AsyncValue<CharacterStatus>>(
      characterStatusProvider,
      (previous, next) {
        if (!context.mounted) return;
        final prevClass = previous?.value?.rpgClass;
        final nextClass = next.value?.rpgClass;
        if (prevClass != null &&
            nextClass != null &&
            prevClass.id != nextClass.id) {
          showClassChangeDialog(context, from: prevClass, to: nextClass);
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Status'),
        actions: [
          IconButton(
            tooltip: 'Riwayat aktivitas',
            icon: const Icon(Icons.history),
            onPressed: () => context.push(AppRoutes.activity),
          ),
        ],
      ),
      body: character.when(
        loading: () => const Center(child: Text('Memuat...')),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Gagal memuat karakter: $error'),
          ),
        ),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Karakter tidak ditemukan.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (status.hasValue) ...[
                HeroCard(profile: profile, status: status.requireValue),
              ] else if (status.hasError) ...[
                PixelPanel(child: Text('Gagal memuat stat: ${status.error}')),
              ] else ...[
                const PixelPanel(child: Text('Memuat atribut...')),
              ],
              const SizedBox(height: 16),
              Consumer(
                builder: (context, ref, _) {
                  final insightsAsync = ref.watch(activeInsightsProvider);
                  return insightsAsync.when(
                    data: (insights) {
                      if (insights.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...insights.take(2).map((insight) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InsightCard(insight: insight),
                              )),
                        ],
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  );
                },
              ),
              const SizedBox(height: 16),
              PixelButton(
                label: 'CATAT AKTIVITAS',
                icon: Icons.add,
                onPressed: () => _openActivityForm(context),
              ),
              const SizedBox(height: 16),
              const StreakQuestRow(),
              const SizedBox(height: 16),
              const WeeklyChallengeCard(),
              if (status.hasValue) ...[
                const SizedBox(height: 16),
                StatsRadarCard(stats: status.requireValue.stats),
                const SizedBox(height: 16),
                StatListCard(stats: status.requireValue.stats),
              ],
            ],
          );
        },
      ),
    );
  }
}
