import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/character_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/features/settings/profile_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('menampilkan lalu mengedit nama dan avatar', (tester) async {
    await CharacterRepository(
      db,
      clock: const SystemClock(),
    ).save(name: 'Raka', avatarId: 1);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildPixelTheme(),
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Raka'), findsOneWidget);

    await tester.tap(find.text('EDIT KARAKTER'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Karakter'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Raka Baru');
    await tester.tap(find.byKey(const ValueKey('avatar-option-6')));
    await tester.pump();

    final submit = find.byKey(const ValueKey('character-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Raka Baru'), findsOneWidget);

    final rows = await db.select(db.playerCharacters).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Raka Baru');
    expect(rows.single.avatarId, 6);

    // Tutup tree lebih dulu agar drift membatalkan stream query (timer
    // pembatalan) sebelum flutter_test memeriksa timer yang tersisa.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
