import 'package:naik_level/domain/class_resolver.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';
import 'package:naik_level/domain/level_calculator.dart';

/// Ringkasan status karakter untuk Home (PRD F2).
///
/// Level global = level dari total XP seluruh stat dengan kurva `x2`
/// (PRD 7.2). Murni Dart, sehingga mudah di-unit-test.
class CharacterStatus {
  const CharacterStatus({
    required this.stats,
    required this.globalXp,
    required this.globalProgress,
    required this.title,
    this.rpgClass,
  });

  factory CharacterStatus.fromStats(List<StatProgress> stats) {
    final globalXp = stats.fold(0, (total, stat) => total + stat.totalXp);
    const globalCalculator = LevelCalculator.global();
    final progress = globalCalculator.progress(globalXp);

    final statXpMap = <StatKey, int>{
      for (final stat in stats) stat.statKey: stat.totalXp,
    };

    return CharacterStatus(
      stats: List.unmodifiable(stats),
      globalXp: globalXp,
      globalProgress: progress,
      title: LevelCalculator.titleForGlobalLevel(progress.level),
      rpgClass: ClassResolver.resolve(statXpMap),
    );
  }

  final List<StatProgress> stats;
  final int globalXp;
  final LevelProgress globalProgress;
  final String title;
  final RpgClass? rpgClass;

  int get globalLevel => globalProgress.level;
  double get globalFraction => globalProgress.fraction;
  int get globalXpIntoLevel => globalProgress.xpIntoLevel;
  int get globalXpNeededForNext => globalProgress.xpNeededForNext;
  bool get isMaxGlobalLevel => globalProgress.isMaxLevel;
}
