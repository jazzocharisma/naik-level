import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/avatar/avatar_catalog.dart';

void main() {
  test('menyediakan minimal 6 avatar dengan id unik', () {
    final ids = AvatarCatalog.all.map((sprite) => sprite.id).toList();

    expect(ids.length, greaterThanOrEqualTo(6));
    expect(ids.toSet().length, ids.length);

    final names = AvatarCatalog.all.map((sprite) => sprite.name).toList();
    expect(names.toSet().length, names.length);
  });

  test('setiap sprite berupa grid 12x12 dengan simbol yang dikenal', () {
    const symbols = {'H', 'S', 'E', 'M', 'B', 'A', '.'};

    for (final sprite in AvatarCatalog.all) {
      expect(sprite.rows, hasLength(12), reason: sprite.name);
      for (final row in sprite.rows) {
        expect(row.length, 12, reason: '${sprite.name}: "$row"');
        expect(row.split('').toSet().difference(symbols), isEmpty);
      }
    }
  });

  test('byId mengembalikan sprite yang tepat atau null', () {
    expect(AvatarCatalog.byId(1)?.name, 'Warrior');
    expect(AvatarCatalog.byId(6)?.name, 'Healer');
    expect(AvatarCatalog.byId(99), isNull);
  });
}
