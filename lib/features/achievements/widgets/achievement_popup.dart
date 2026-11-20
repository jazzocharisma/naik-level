import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/entities/achievement.dart';

class AchievementPopup extends StatelessWidget {
  const AchievementPopup({required this.achievement, super.key});

  final Achievement achievement;

  Color _rarityColor() {
    return switch (achievement.rarity) {
      AchievementRarity.common => PixelColors.textPrimary,
      AchievementRarity.rare => PixelColors.blue,
      AchievementRarity.epic => PixelColors.purple,
      AchievementRarity.legendary => PixelColors.gold,
    };
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _rarityColor();

    return Dialog(
      backgroundColor: Colors.transparent,
      child: PixelPanel(
        color: PixelColors.surface,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎉 PENCAPAIAN TERBUKA!',
              style: TextStyle(
                fontFamily: 'PressStart2P',
                fontSize: 10,
                color: PixelColors.gold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: rarityColor, width: 2),
                color: PixelColors.background,
              ),
              child: Column(
                children: [
                  Text(
                    achievement.name,
                    style: TextStyle(
                      fontFamily: 'PressStart2P',
                      fontSize: 12,
                      color: rarityColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    achievement.description,
                    style: const TextStyle(
                      fontFamily: 'PixelifySans',
                      fontSize: 14,
                      color: PixelColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PixelButton(
              label: 'KLAIM',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
