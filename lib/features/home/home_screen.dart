import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/character_repository_provider.dart';
import 'package:naik_level/features/activity/widgets/activity_log_sheet.dart';
import 'package:naik_level/features/home/home_providers.dart';
import 'package:naik_level/features/home/widgets/hero_card.dart';
import 'package:naik_level/features/home/widgets/stat_list_card.dart';
import 'package:naik_level/features/home/widgets/stats_radar_card.dart';
import 'package:naik_level/features/home/widgets/streak_quest_row.dart';

/// Status screen (PRD F2).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openActivityForm(BuildContext context) async {
    final log = await showActivityLogSheet(context);
    if (log == null || !context.mounted) {
      return;
    }

    final message = log.xpEarned > 0
        ? '+${log.xpEarned} XP dicatat!'
        : 'Aktivitas tercatat • daily cap tercapai, 0 XP';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);
    final status = ref.watch(characterStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Status')),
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
