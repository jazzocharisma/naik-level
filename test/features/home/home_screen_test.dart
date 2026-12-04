import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/character_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';
import 'package:naik_level/features/home/home_screen.dart';

import '../../support/widget_test_utils.dart';

void main() {
  late AppDatabase db;
  late XpRepository xp;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    xp = XpRepository(db, clock: const SystemClock());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedCharacter(String name) async {
    await CharacterRepository(
      db,
      clock: const SystemClock(),
    ).save(name: name, avatarId: 2);
  }

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(theme: buildPixelTheme(), home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollToStats(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('WLT'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan kartu karakter, level global, radar, dan 6 stat', (
    tester,
  ) async {
    await seedCharacter('Raka');
    await xp.award(
      stat: StatKey.str,
      amount: 100,
      sourceType: XpSourceType.activity,
    );
    await xp.award(
      stat: StatKey.intelligence,
      amount: 650,
      sourceType: XpSourceType.activity,
    );
    await xp.award(
      stat: StatKey.vit,
      amount: 150,
      sourceType: XpSourceType.activity,
    );
    await xp.award(
      stat: StatKey.cha,
      amount: 300,
      sourceType: XpSourceType.activity,
    );
    await xp.award(
      stat: StatKey.dis,
      amount: 50,
      sourceType: XpSourceType.activity,
    );
    await xp.award(
      stat: StatKey.wlt,
      amount: 1000,
      sourceType: XpSourceType.activity,
    );

    await pumpHome(tester);

    expect(find.text('Raka'), findsOneWidget);
    expect(find.textContaining('Apprentice'), findsOneWidget);
    expect(find.text('250 / 1000 XP menuju level 6'), findsOneWidget);
    expect(find.byType(RadarChart), findsOneWidget);
    expect(find.text('0 hari'), findsOneWidget);
    expect(find.text('0/10'), findsOneWidget);

    await scrollToStats(tester);

    for (final stat in StatKey.values) {
      expect(find.text(stat.code), findsOneWidget, reason: stat.code);
    }

    await disposeWidgetTree(tester);
  });

  testWidgets('karakter baru tampil level 1 dan XP kosong', (tester) async {
    await seedCharacter('Raka');

    await pumpHome(tester);

    expect(find.textContaining('Novice'), findsOneWidget);
    expect(find.text('0 / 200 XP menuju level 2'), findsOneWidget);

    await scrollToStats(tester);

    expect(find.text('0/100 XP'), findsNWidgets(6));

    await disposeWidgetTree(tester);
  });

  testWidgets('tombol catat aktivitas membuka form', (tester) async {
    await seedCharacter('Raka');
    await pumpHome(tester);

    await tester.tap(find.text('CATAT AKTIVITAS'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('activity-save')), findsOneWidget);
    expect(find.text('+45 XP'), findsOneWidget);

    await disposeWidgetTree(tester);
  });

  testWidgets('menyimpan aktivitas menampilkan animasi +XP', (tester) async {
    await seedCharacter('Raka');
    await pumpHome(tester);

    await tester.tap(find.text('CATAT AKTIVITAS'));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('activity-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);

    // Tunggu sheet tertutup, lalu animasi +XP muncul.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('+45 XP'), findsOneWidget);
    expect(find.text('STR'), findsWidgets);

    await tester.pumpAndSettle();
    expect(find.text('+45 XP'), findsNothing);
    expect(find.text('1 hari'), findsOneWidget);

    await disposeWidgetTree(tester);
  });

  testWidgets('level naik menampilkan dialog level-up', (tester) async {
    await seedCharacter('Raka');
    await xp.award(
      stat: StatKey.str,
      amount: 90,
      sourceType: XpSourceType.activity,
    );
    await pumpHome(tester);

    await tester.tap(find.text('CATAT AKTIVITAS'));
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('activity-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('LEVEL UP!'), findsOneWidget);
    expect(find.text('LV 1  →  LV 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('levelup-close')));
    await tester.pumpAndSettle();

    expect(find.text('LEVEL UP!'), findsNothing);

    await disposeWidgetTree(tester);
  });
}
