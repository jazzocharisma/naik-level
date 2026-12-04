import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/features/home/stat_detail_screen.dart';

import '../../support/widget_test_utils.dart';

void main() {
  late AppDatabase db;
  late ActivityRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ActivityRepository(
      db,
      xpRepository: XpRepository(db, clock: const SystemClock()),
      clock: const SystemClock(),
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('menampilkan total XP, level, grafik, dan log terbaru', (
    tester,
  ) async {
    final categories = await repo.getCategories();
    final created = await repo.create(
      categoryId: categories.first.id,
      durationMinutes: 30,
      difficulty: Difficulty.normal,
      note: 'tes grafik',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildPixelTheme(),
          home: const StatDetailScreen(stat: StatKey.str),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Strength'), findsOneWidget);
    expect(find.text('LV 1'), findsOneWidget);
    expect(find.text('TOTAL XP'), findsOneWidget);
    expect(find.text('45 XP'), findsOneWidget);
    expect(find.text('AKTIVITAS TERBARU'), findsOneWidget);
    expect(find.textContaining('30 mnt'), findsOneWidget);
    expect(find.text('tes grafik'), findsOneWidget);
    expect(created.xpEarned, 45);

    await disposeWidgetTree(tester);
  });
}
