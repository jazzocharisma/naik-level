import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/achievement_engine.dart';
import 'package:naik_level/features/achievements/achievement_providers.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const engine = AchievementEngine();
    final all = engine.allAchievements;

    final unlockedAsync = ref.watch(achievementUnlockedIdsProvider);

    return Scaffold(
      backgroundColor: PixelColors.background,
      appBar: AppBar(
        title: const Text(
          'PENCAPAIAN',
          style: TextStyle(fontFamily: 'PressStart2P', fontSize: 14),
        ),
        backgroundColor: PixelColors.surface,
      ),
      body: unlockedAsync.when(
        data: (unlockedIds) {
          final unlockedSet = unlockedIds.toSet();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: all.length,
            itemBuilder: (context, index) {
              final ach = all[index];
              final isUnlocked = unlockedSet.contains(ach.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PixelPanel(
                  color: isUnlocked
                      ? PixelColors.surface
                      : PixelColors.surface.withValues(alpha: 0.5),
                  child: Row(
                    children: [
                      Icon(
                        isUnlocked ? Icons.military_tech : Icons.lock,
                        color: isUnlocked
                            ? PixelColors.gold
                            : PixelColors.textMuted,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUnlocked ? ach.name : '???',
                              style: TextStyle(
                                fontFamily: 'PressStart2P',
                                fontSize: 10,
                                color: isUnlocked
                                    ? PixelColors.textPrimary
                                    : PixelColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isUnlocked
                                  ? ach.description
                                  : 'Selesaikan syarat tersembunyi',
                              style: const TextStyle(
                                fontFamily: 'PixelifySans',
                                fontSize: 12,
                                color: PixelColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
