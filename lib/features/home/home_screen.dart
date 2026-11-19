import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/character_repository_provider.dart';
import 'package:naik_level/features/activity/widgets/activity_log_sheet.dart';
import 'package:naik_level/features/activity/widgets/level_up_dialog.dart';
import 'package:naik_level/features/activity/widgets/xp_gain_overlay.dart';
import 'package:naik_level/features/home/home_providers.dart';
import 'package:naik_level/features/home/widgets/hero_card.dart';
import 'package:naik_level/features/home/widgets/stat_list_card.dart';
import 'package:naik_level/features/home/widgets/stats_radar_card.dart';
import 'package:naik_level/features/home/widgets/streak_quest_row.dart';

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
              PixelButton(
                label: 'CATAT AKTIVITAS',
                icon: Icons.add,
                onPressed: () => _openActivityForm(context),
              ),
              const SizedBox(height: 16),
              const StreakQuestRow(),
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
