import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/features/activity/widgets/activity_log_sheet.dart';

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
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: buildPixelTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showActivityLogSheet(context),
                child: const Text('BUKA'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('BUKA'));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    final save = find.byKey(const Key('activity-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan kategori, durasi, dan preview XP', (tester) async {
    await openSheet(tester);

    expect(find.text('CATAT AKTIVITAS'), findsOneWidget);
    expect(find.text('Latihan Beban'), findsOneWidget);
    expect(find.text('+45 XP'), findsOneWidget);
    expect(find.textContaining('0/300 XP'), findsOneWidget);
  });

  testWidgets('mengubah durasi memperbarui preview', (tester) async {
    await openSheet(tester);

    await tester.enterText(find.byKey(const Key('activity-duration')), '60');
    await tester.pumpAndSettle();

    expect(find.text('+90 XP'), findsOneWidget);
  });

  testWidgets('memilih kategori lain memakai rate stat tersebut', (
    tester,
  ) async {
    await openSheet(tester);

    await tester.tap(find.byKey(const Key('activity-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Membaca').last);
    await tester.pumpAndSettle();

    expect(find.text('+30 XP'), findsOneWidget);
  });

  testWidgets('kesulitan HARD menaikkan XP', (tester) async {
    await openSheet(tester);

    await tester.tap(find.byKey(const Key('difficulty-hard')));
    await tester.pumpAndSettle();

    expect(find.text('+59 XP'), findsOneWidget);
  });

  testWidgets('menyimpan log menulis ledger dan menutup sheet', (tester) async {
    await openSheet(tester);

    await tapSave(tester);

    expect(find.text('SIMPAN LOG'), findsNothing);

    final logs = await db.select(db.activityLogs).get();
    expect(logs, hasLength(1));
    expect(logs.single.durationMin, 30);
    expect(logs.single.xpEarned, 45);

    final events = await db.select(db.xpEvents).get();
    expect(events, hasLength(1));
    expect(events.single.amount, 45);
    expect(events.single.sourceId, logs.single.id);
  });

  testWidgets('durasi kosong menampilkan error dan tidak menyimpan', (
    tester,
  ) async {
    await openSheet(tester);

    await tester.enterText(find.byKey(const Key('activity-duration')), '');
    await tapSave(tester);

    expect(find.text('Isi durasi 1-1440 menit'), findsOneWidget);
    expect(await db.select(db.activityLogs).get(), isEmpty);
    expect(await db.select(db.xpEvents).get(), isEmpty);
  });

  testWidgets('bisa mencatat aktivitas untuk kemarin', (tester) async {
    await openSheet(tester);

    await tester.tap(find.byKey(const Key('date-yesterday')));
    await tester.pumpAndSettle();
    await tapSave(tester);

    final logs = await db.select(db.activityLogs).get();
    expect(logs, hasLength(1));

    final yesterday = localDateKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    expect(localDateKey(logs.single.loggedAt), yesterday);

    final events = await db.select(db.xpEvents).get();
    expect(events.single.occurredOn, yesterday);
  });

  testWidgets('mode edit terisi dan menyimpan perubahan tanpa dobel XP', (
    tester,
  ) async {
    final repo = ActivityRepository(
      db,
      xpRepository: XpRepository(db, clock: const SystemClock()),
      clock: const SystemClock(),
    );
    final created = await repo.create(
      categoryId: (await repo.getCategories()).first.id,
      durationMinutes: 60,
      difficulty: Difficulty.normal,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildPixelTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () =>
                      showEditActivityLogSheet(context, log: created.log),
                  child: const Text('EDIT'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('EDIT'));
    await tester.pumpAndSettle();

    expect(find.text('EDIT AKTIVITAS'), findsOneWidget);
    final durationField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('activity-duration')),
        matching: find.byType(TextField),
      ),
    );
    expect(durationField.controller?.text, '60');
    expect(find.text('+90 XP'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('activity-duration')), '30');
    await tester.pumpAndSettle();
    expect(find.text('+45 XP'), findsOneWidget);

    await tapSave(tester);

    final rows = await db.select(db.activityLogs).get();
    expect(rows, hasLength(1));
    expect(rows.single.durationMin, 30);
    expect(rows.single.xpEarned, 45);

    final events = await db.select(db.xpEvents).get();
    expect(events, hasLength(1));
    expect(events.single.amount, 45);
    expect(events.single.sourceId, created.log.id);
  });
}
