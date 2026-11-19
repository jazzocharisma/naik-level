import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/character_status.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';
import 'package:naik_level/domain/level_calculator.dart';

StatProgress _stat(StatKey key, int xp) {
  return StatProgress(
    statKey: key,
    totalXp: xp,
    levelProgress: const LevelCalculator.stat().progress(xp),
  );
}

void main() {
  test('total XP global adalah jumlah seluruh stat', () {
    final status = CharacterStatus.fromStats([
      _stat(StatKey.str, 100),
      _stat(StatKey.intelligence, 250),
      _stat(StatKey.vit, 50),
    ]);

    expect(status.globalXp, 400);
  });

  test('level global memakai kurva faktor 100', () {
    // 200 XP = tepat level 2; level berikutnya butuh 600 total.
    final status = CharacterStatus.fromStats([
      _stat(StatKey.intelligence, 200),
    ]);

    expect(status.globalLevel, 2);
    expect(status.globalXpIntoLevel, 0);
    expect(status.globalXpNeededForNext, 400);
    expect(status.globalFraction, 0);
  });

  test('fraction level global dihitung dari rentang level', () {
    final status = CharacterStatus.fromStats([_stat(StatKey.str, 300)]);

    expect(status.globalLevel, 2);
    expect(status.globalFraction, closeTo(0.25, 1e-9));
  });

  test('title mengikuti level global', () {
    // 38.000 XP = level 20.
    final status = CharacterStatus.fromStats([_stat(StatKey.wlt, 38000)]);

    expect(status.globalLevel, 20);
    expect(status.title, 'Veteran');
  });

  test('tanpa XP: level 1 dan Novice', () {
    final status = CharacterStatus.fromStats([
      _stat(StatKey.str, 0),
      _stat(StatKey.vit, 0),
    ]);

    expect(status.globalXp, 0);
    expect(status.globalLevel, 1);
    expect(status.title, 'Novice');
    expect(status.isMaxGlobalLevel, isFalse);
  });
}
