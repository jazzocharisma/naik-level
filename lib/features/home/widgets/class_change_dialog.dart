import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/domain/class_resolver.dart';

/// Dialog pergantian kelas RPG (PRD F11-AC3).
Future<void> showClassChangeDialog(
  BuildContext context, {
  required RpgClass from,
  required RpgClass to,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Class Change',
    barrierColor: Colors.black.withValues(alpha: 0.7),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => Center(
      child: ClassChangeDialog(from: from, to: to),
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

class ClassChangeDialog extends StatelessWidget {
  const ClassChangeDialog({
    required this.from,
    required this.to,
    super.key,
  });

  final RpgClass from;
  final RpgClass to;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: PixelPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome,
                color: PixelColors.gold,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'KELAS BERUBAH!',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  color: PixelColors.gold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${from.titleIndonesian}  →  ${to.titleIndonesian}',
                style: const TextStyle(
                  fontFamily: PixelFonts.heading,
                  fontSize: 14,
                  color: PixelColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                to.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: PixelColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              PixelButton(
                key: const Key('class-change-close'),
                label: 'MENGERTI',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
