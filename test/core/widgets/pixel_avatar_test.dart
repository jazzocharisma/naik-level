import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/avatar/avatar_catalog.dart';
import 'package:naik_level/core/widgets/pixel_avatar.dart';

void main() {
  testWidgets('merender semua avatar tanpa error', (tester) async {
    for (final sprite in AvatarCatalog.all) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: PixelAvatar(avatarId: sprite.id, size: 48)),
        ),
      );

      expect(find.byType(PixelAvatar), findsOneWidget);
    }
  });

  testWidgets('id tidak dikenal memakai avatar pertama', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: PixelAvatar(avatarId: 999, size: 48)),
      ),
    );

    expect(find.bySemanticsLabel('Avatar Warrior'), findsOneWidget);
    handle.dispose();
  });
}
