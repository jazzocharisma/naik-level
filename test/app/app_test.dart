import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/app/app.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/character_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/features/home/home_screen.dart';
import 'package:naik_level/features/onboarding/onboarding_screen.dart';
import 'package:naik_level/features/quests/quests_screen.dart';

import '../support/widget_test_utils.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget app({required bool onboardingDone}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        onboardingStatusProvider.overrideWith(
          () => OnboardingStatus(initial: onboardingDone),
        ),
      ],
      child: const NaikLevelApp(),
    );
  }

  testWidgets('onboarding selesai: Home tampil dan bisa pindah tab', (
    tester,
  ) async {
    await CharacterRepository(
      db,
      clock: const SystemClock(),
    ).save(name: 'Raka', avatarId: 1);

    await tester.pumpWidget(app(onboardingDone: true));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Raka'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(QuestsScreen), findsOneWidget);

    await disposeWidgetTree(tester);
  });

  testWidgets('belum onboarding: diarahkan ke layar Onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(app(onboardingDone: false));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });
}
