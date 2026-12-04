import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/features/settings/settings_screen.dart';

import '../../support/widget_test_utils.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('menampilkan pengaturan dan toggle setting dapat diklik', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildPixelTheme(),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Tampilan & Feedback'), findsOneWidget);
    expect(find.text('Tema Gelap'), findsOneWidget);
    expect(find.text('Suara'), findsOneWidget);
    expect(find.text('Haptic'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);

    // Toggle suara
    await tester.tap(find.byType(Switch).at(1));
    await tester.pumpAndSettle();

    // Verifikasi tersimpan di DB
    final rows = await db.select(db.settings).get();
    final soundRow = rows.firstWhere((r) => r.key == 'sound_enabled');
    expect(soundRow.value, 'false');

    await disposeWidgetTree(tester);
  });
}
