import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/class_resolver.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

void main() {
  group('ClassResolver (PRD 7.7)', () {
    test('totalXp < 300 menghasilkan Newbie', () {
      final map = {
        StatKey.str: 50,
        StatKey.intelligence: 50,
      };
      final rpgClass = ClassResolver.resolve(map);
      expect(rpgClass.id, 'newbie');
    });

    test('WLT tertinggi dan >= 25% menghasilkan Merchant', () {
      final map = {
        StatKey.str: 50,
        StatKey.intelligence: 50,
        StatKey.wlt: 200, // total 300, share WLT = 200/300 = 66.7%
      };
      final rpgClass = ClassResolver.resolve(map);
      expect(rpgClass.id, 'merchant');
    });

    test('INT tertinggi dan >= 25% menghasilkan Scholar', () {
      final map = {
        StatKey.str: 100,
        StatKey.intelligence: 300, // total 400, share INT = 75%
      };
      final rpgClass = ClassResolver.resolve(map);
      expect(rpgClass.id, 'scholar');
    });

    test('STR tertinggi dan >= 25% menghasilkan Warrior', () {
      final map = {
        StatKey.str: 350,
        StatKey.intelligence: 50,
      };
      final rpgClass = ClassResolver.resolve(map);
      expect(rpgClass.id, 'warrior');
    });

    test('Stat seimbang dengan selisih max-min < 15% menghasilkan Adventurer', () {
      // 6 stats rata-rata: total 600, masing-masing 100 (share 16.6% < 25%)
      final map = {
        StatKey.str: 100,
        StatKey.intelligence: 100,
        StatKey.vit: 100,
        StatKey.cha: 100,
        StatKey.dis: 100,
        StatKey.wlt: 100,
      };
      final rpgClass = ClassResolver.resolve(map);
      expect(rpgClass.id, 'adventurer');
    });
  });
}
