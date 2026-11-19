import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/level_calculator.dart';

/// Kondisi satu stat: total XP beserta posisinya di dalam level.
class StatProgress {
  const StatProgress({
    required this.statKey,
    required this.totalXp,
    required this.levelProgress,
  });

  final StatKey statKey;
  final int totalXp;
  final LevelProgress levelProgress;

  int get level => levelProgress.level;
  int get xpIntoLevel => levelProgress.xpIntoLevel;
  int get xpNeededForNext => levelProgress.xpNeededForNext;
  bool get isMaxLevel => levelProgress.isMaxLevel;

  /// 0.0-1.0, untuk progress bar.
  double get fraction => levelProgress.fraction;
}
