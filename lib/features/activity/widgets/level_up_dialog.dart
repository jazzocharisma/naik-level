import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';

/// Dialog level-up dengan animasi scale/fade (PRD F4-AC3).
Future<void> showLevelUpDialog(
  BuildContext context, {
  required StatProgress before,
  required StatProgress after,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Level up',
    barrierColor: Colors.black.withValues(alpha: 0.7),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => Center(
      child: LevelUpDialog(before: before, after: after),
    ),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}

class LevelUpDialog extends StatelessWidget {
  const LevelUpDialog({required this.before, required this.after, super.key});

  final StatProgress before;
  final StatProgress after;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = colorForStat(before.statKey);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: PixelPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconForStat(before.statKey), color: color, size: 48),
              const SizedBox(height: 12),
              Text(
                'LEVEL UP!',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  color: PixelColors.gold,
                ),
              ),
              const SizedBox(height: 12),
              Text(before.statKey.label, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                'LV ${before.level}  →  LV ${after.level}',
                style: const TextStyle(
                  fontFamily: PixelFonts.heading,
                  fontSize: 14,
                  color: PixelColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              PixelButton(
                key: const Key('levelup-close'),
                label: 'LANJUT',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
