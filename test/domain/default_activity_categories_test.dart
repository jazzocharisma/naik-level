import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/domain/default_activity_categories.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

void main() {
  test('menyediakan minimal 20 kategori bawaan dengan nama unik', () {
    expect(defaultActivityCategories.length, greaterThanOrEqualTo(20));
    expect(
      defaultActivityCategories.map((c) => c.name).toSet(),
      hasLength(defaultActivityCategories.length),
    );
  });

  test('setiap kategori punya kunci ikon dan rate XP yang valid', () {
    for (final category in defaultActivityCategories) {
      expect(category.icon, isNotEmpty, reason: category.name);
      expect(
        category.xpRate,
        inInclusiveRange(
          GameConfig.minCategoryRate,
          GameConfig.maxCategoryRate,
        ),
        reason: category.name,
      );
    }
  });

  test('kategori mencakup 5 stat manual (DIS dari streak/quest)', () {
    final stats = defaultActivityCategories.map((c) => c.stat).toSet();

    expect(stats, {
      StatKey.str,
      StatKey.intelligence,
      StatKey.vit,
      StatKey.cha,
      StatKey.wlt,
    });
    expect(stats, isNot(contains(StatKey.dis)));
  });
}
