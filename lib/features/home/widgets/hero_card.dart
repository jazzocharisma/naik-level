import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/widgets/pixel_avatar.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/core/widgets/pixel_progress_bar.dart';
import 'package:naik_level/domain/character_status.dart';
import 'package:naik_level/domain/entities/character_profile.dart';

/// Kartu karakter di Home (PRD F2-AC1): avatar, nama, title, level & XP global.
class HeroCard extends StatelessWidget {
  const HeroCard({required this.profile, required this.status, super.key});

  final CharacterProfile profile;
  final CharacterStatus status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final xpLabel = status.isMaxGlobalLevel
        ? '${status.globalXp} XP • LEVEL MAKSIMUM'
        : '${status.globalXpIntoLevel} / ${status.globalXpNeededForNext} XP '
              'menuju level ${status.globalLevel + 1}';

    return PixelPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: PixelColors.background,
                  border: Border.all(color: PixelColors.border, width: 4),
                ),
                child: PixelAvatar(avatarId: profile.avatarId, size: 64),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${status.title}  •  ${status.rpgClass?.titleIndonesian ?? '-'}  •  LV ${status.globalLevel}',
                      style: const TextStyle(
                        fontFamily: PixelFonts.heading,
                        fontSize: 10,
                        color: PixelColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PixelProgressBar(
            value: status.globalFraction,
            animate: true,
            semanticLabel: 'XP global',
          ),
          const SizedBox(height: 8),
          Text(xpLabel, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
