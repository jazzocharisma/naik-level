import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';
import 'package:naik_level/domain/level_calculator.dart';
import 'package:naik_level/features/activity/widgets/level_up_dialog.dart';

StatProgress _stat(int xp) {
  return StatProgress(
    statKey: StatKey.str,
    totalXp: xp,
    levelProgress: const LevelCalculator.stat().progress(xp),
  );
}

void main() {
  Widget launcher({required StatProgress before, required StatProgress after}) {
    return MaterialApp(
      theme: buildPixelTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () =>
                  showLevelUpDialog(context, before: before, after: after),
              child: const Text('MULAI'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('menampilkan stat dan level baru, lalu bisa ditutup', (
    tester,
  ) async {
    await tester.pumpWidget(launcher(before: _stat(90), after: _stat(150)));

    await tester.tap(find.text('MULAI'));
    await tester.pumpAndSettle();

    expect(find.text('LEVEL UP!'), findsOneWidget);
    expect(find.text('Strength'), findsOneWidget);
    expect(find.text('LV 1  →  LV 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('levelup-close')));
    await tester.pumpAndSettle();

    expect(find.text('LEVEL UP!'), findsNothing);
  });
}
