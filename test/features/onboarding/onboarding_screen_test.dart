import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/app/app.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/widgets/pixel_avatar.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/features/home/home_screen.dart';
import 'package:naik_level/features/onboarding/onboarding_screen.dart';

import '../../support/widget_test_utils.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget app() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        onboardingStatusProvider.overrideWith(() => OnboardingStatus()),
      ],
      child: const NaikLevelApp(),
    );
  }

  Future<void> openCreationPage(WidgetTester tester) async {
    await tester.tap(find.text('LEWATI'));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan tutorial yang bisa dilewati', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.textContaining('Selamat datang'), findsOneWidget);

    await openCreationPage(tester);

    expect(find.text('Buat Karakter'), findsOneWidget);
    expect(find.byType(PixelAvatar), findsNWidgets(6));
  });

  testWidgets('nama kosong tidak membuat karakter', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await openCreationPage(tester);

    final submit = find.byKey(const ValueKey('character-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Nama tidak boleh kosong'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(await db.select(db.playerCharacters).get(), isEmpty);
  });

  testWidgets('membuat karakter menyimpan data dan masuk Home', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await openCreationPage(tester);

    await tester.enterText(find.byType(TextFormField), '  Raka  ');
    await tester.tap(find.byKey(const ValueKey('avatar-option-3')));
    await tester.pump();

    final submit = find.byKey(const ValueKey('character-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    final rows = await db.select(db.playerCharacters).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Raka');
    expect(rows.single.avatarId, 3);

    await disposeWidgetTree(tester);
  });
}
