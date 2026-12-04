import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/features/activity/activity_history_screen.dart';

import '../../support/widget_test_utils.dart';

class _FixedClock implements Clock {
  _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  final now = DateTime(2026, 11, 20, 10);
  final yesterday = DateTime(2026, 11, 19, 9);

  late AppDatabase db;
  late _FixedClock clock;
  late ActivityRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = _FixedClock(now);
    repo = ActivityRepository(
      db,
      xpRepository: XpRepository(db, clock: clock),
      clock: clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<ActivityLog> seed({
    required String categoryName,
    required int minutes,
    Difficulty difficulty = Difficulty.normal,
    DateTime? at,
    String? note,
  }) async {
    final categories = await repo.getCategories();
    final category = categories.firstWhere((c) => c.name == categoryName);
    final result = await repo.create(
      categoryId: category.id,
      durationMinutes: minutes,
      difficulty: difficulty,
      loggedAt: at,
      note: note,
    );
    return result.log;
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
        ],
        child: MaterialApp(
          theme: buildPixelTheme(),
          home: const ActivityHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan log dengan kategori dan XP', (tester) async {
    await seed(categoryName: 'Latihan Beban', minutes: 60);
    await seed(categoryName: 'Membaca', minutes: 30, note: 'bab 3');

    await pumpScreen(tester);

    expect(find.text('2 LOG'), findsOneWidget);
    expect(find.text('Latihan Beban'), findsOneWidget);
    expect(find.text('+90 XP'), findsOneWidget);
    expect(find.text('Membaca'), findsOneWidget);
    expect(find.text('+30 XP'), findsOneWidget);
    expect(find.text('bab 3'), findsOneWidget);

    await disposeWidgetTree(tester);
  });

  testWidgets('filter stat menyaring daftar', (tester) async {
    await seed(categoryName: 'Latihan Beban', minutes: 60);
    await seed(categoryName: 'Membaca', minutes: 30);

    await pumpScreen(tester);
    await tester.tap(find.byKey(const Key('history-stat-INT')));
    await tester.pumpAndSettle();

    expect(find.text('1 LOG'), findsOneWidget);
    expect(find.text('Membaca'), findsOneWidget);
    expect(find.text('Latihan Beban'), findsNothing);

    await disposeWidgetTree(tester);
  });

  testWidgets('filter hari menyaring daftar', (tester) async {
    await seed(categoryName: 'Latihan Beban', minutes: 60);
    await seed(categoryName: 'Membaca', minutes: 30, at: yesterday);

    await pumpScreen(tester);
    await tester.tap(find.byKey(const Key('history-day-today')));
    await tester.pumpAndSettle();

    expect(find.text('1 LOG'), findsOneWidget);
    expect(find.text('Latihan Beban'), findsOneWidget);
    expect(find.text('Membaca'), findsNothing);

    await disposeWidgetTree(tester);
  });

  testWidgets('edit log memperbarui durasi dan XP', (tester) async {
    final log = await seed(categoryName: 'Latihan Beban', minutes: 60);
    await pumpScreen(tester);

    await tester.tap(find.byKey(Key('activity-edit-${log.id}')));
    await tester.pumpAndSettle();

    expect(find.text('EDIT AKTIVITAS'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('activity-duration')), '30');
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('activity-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Log diperbarui • +45 XP'), findsOneWidget);
    expect(find.textContaining('30 mnt'), findsOneWidget);

    final rows = await db.select(db.activityLogs).get();
    expect(rows, hasLength(1));
    expect(rows.single.durationMin, 30);
    expect(rows.single.xpEarned, 45);

    final events = await db.select(db.xpEvents).get();
    expect(events, hasLength(1));
    expect(events.single.amount, 45);

    await disposeWidgetTree(tester);
  });

  testWidgets('hapus log meminta konfirmasi lalu menghapus XP', (tester) async {
    final log = await seed(categoryName: 'Latihan Beban', minutes: 60);
    await pumpScreen(tester);

    await tester.tap(find.byKey(Key('activity-delete-${log.id}')));
    await tester.pumpAndSettle();

    expect(find.text('HAPUS LOG?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('activity-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('HAPUS LOG?'), findsNothing);
    expect(find.text('Belum ada aktivitas untuk filter ini.'), findsOneWidget);
    expect(find.text('Log dihapus • XP dihitung ulang'), findsOneWidget);
    expect(await db.select(db.activityLogs).get(), isEmpty);
    expect(await db.select(db.xpEvents).get(), isEmpty);

    await disposeWidgetTree(tester);
  });

  testWidgets('batal menghapus membiarkan log tetap ada', (tester) async {
    final log = await seed(categoryName: 'Latihan Beban', minutes: 60);
    await pumpScreen(tester);

    await tester.tap(find.byKey(Key('activity-delete-${log.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity-delete-cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Latihan Beban'), findsOneWidget);
    expect(await db.select(db.activityLogs).get(), hasLength(1));

    await disposeWidgetTree(tester);
  });
}
