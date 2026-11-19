import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

/// Warna dan ikon per stat (PRD bagian 10: warna per stat + jangan hanya
/// mengandalkan warna, jadi selalu ada ikon/label).
Color colorForStat(StatKey stat) {
  return switch (stat) {
    StatKey.str => PixelColors.statStr,
    StatKey.intelligence => PixelColors.statInt,
    StatKey.vit => PixelColors.statVit,
    StatKey.cha => PixelColors.statCha,
    StatKey.dis => PixelColors.statDis,
    StatKey.wlt => PixelColors.statWlt,
  };
}

IconData iconForStat(StatKey stat) {
  return switch (stat) {
    StatKey.str => Icons.fitness_center,
    StatKey.intelligence => Icons.menu_book,
    StatKey.vit => Icons.favorite,
    StatKey.cha => Icons.groups,
    StatKey.dis => Icons.bolt,
    StatKey.wlt => Icons.payments,
  };
}
