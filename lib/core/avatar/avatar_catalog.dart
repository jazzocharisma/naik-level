import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';

/// Warna untuk tiap simbol pada sprite avatar.
///
/// Simbol sprite: `H` hair/helmet, `S` skin, `E` eye, `M` mouth,
/// `B` body/outfit, `A` accent, `.` transparan.
class AvatarPalette {
  const AvatarPalette({
    required this.hair,
    required this.skin,
    required this.eye,
    required this.mouth,
    required this.outfit,
    required this.accent,
  });

  final Color hair;
  final Color skin;
  final Color eye;
  final Color mouth;
  final Color outfit;
  final Color accent;

  Color? colorFor(String symbol) {
    return switch (symbol) {
      'H' => hair,
      'S' => skin,
      'E' => eye,
      'M' => mouth,
      'B' => outfit,
      'A' => accent,
      _ => null,
    };
  }
}

/// Satu pilihan avatar. `rows` adalah grid 12x12 (baris demi baris).
class AvatarSprite {
  const AvatarSprite({
    required this.id,
    required this.name,
    required this.palette,
    required this.rows,
  });

  final int id;
  final String name;
  final AvatarPalette palette;
  final List<String> rows;
}

const _face = [
  '.HSSSSSSSSH.',
  '.HSSSSSSSSH.',
  '.SSESSSSESS.',
  '.SSSSSSSSSS.',
  '.SSSSMMSSSS.',
  '..SSSSSSSS..',
];

const _body = ['...BBBBBB...', '..BBBBBBBB..', '.BBBBBBBBBB.', '.BB..BB..BB.'];

/// Enam avatar bawaan (PRD F1-AC1). Dibuat programatik, tanpa aset eksternal.
abstract final class AvatarCatalog {
  static const all = <AvatarSprite>[
    AvatarSprite(
      id: 1,
      name: 'Warrior',
      palette: AvatarPalette(
        hair: PixelColors.hairBrown,
        skin: PixelColors.skinLight,
        eye: PixelColors.background,
        mouth: PixelColors.mouth,
        outfit: PixelColors.red,
        accent: PixelColors.gold,
      ),
      rows: ['.H..HHHH..H.', '.HHHHHHHHHH.', ..._face, ..._body],
    ),
    AvatarSprite(
      id: 2,
      name: 'Mage',
      palette: AvatarPalette(
        hair: PixelColors.hairPurple,
        skin: PixelColors.skinTan,
        eye: PixelColors.background,
        mouth: PixelColors.mouth,
        outfit: PixelColors.blue,
        accent: PixelColors.purple,
      ),
      rows: ['.....HH.....', '....HHHH....', ..._face, ..._body],
    ),
    AvatarSprite(
      id: 3,
      name: 'Rogue',
      palette: AvatarPalette(
        hair: PixelColors.hairSlate,
        skin: PixelColors.skinDark,
        eye: PixelColors.background,
        mouth: PixelColors.mouth,
        outfit: PixelColors.statDis,
        accent: PixelColors.steel,
      ),
      rows: ['...HHHHHH...', '..HHHHHHHH..', ..._face, ..._body],
    ),
    AvatarSprite(
      id: 4,
      name: 'Knight',
      palette: AvatarPalette(
        hair: PixelColors.hairSteel,
        skin: PixelColors.skinLight,
        eye: PixelColors.background,
        mouth: PixelColors.mouth,
        outfit: PixelColors.steelDark,
        accent: PixelColors.gold,
      ),
      rows: ['....AHHA....', '...HHHHHH...', ..._face, ..._body],
    ),
    AvatarSprite(
      id: 5,
      name: 'Ranger',
      palette: AvatarPalette(
        hair: PixelColors.hairGreen,
        skin: PixelColors.skinTan,
        eye: PixelColors.background,
        mouth: PixelColors.mouth,
        outfit: PixelColors.green,
        accent: PixelColors.yellow,
      ),
      rows: ['..HHHHHHHH..', '.HHHHHHHHHH.', ..._face, ..._body],
    ),
    AvatarSprite(
      id: 6,
      name: 'Healer',
      palette: AvatarPalette(
        hair: PixelColors.hairPink,
        skin: PixelColors.skinLight,
        eye: PixelColors.background,
        mouth: PixelColors.mouth,
        outfit: PixelColors.textPrimary,
        accent: PixelColors.green,
      ),
      rows: ['..A.AAAA.A..', '...HHHHHH...', ..._face, ..._body],
    ),
  ];

  static AvatarSprite? byId(int id) {
    for (final sprite in all) {
      if (sprite.id == id) {
        return sprite;
      }
    }
    return null;
  }
}
