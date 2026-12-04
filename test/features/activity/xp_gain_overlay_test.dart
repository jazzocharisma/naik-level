import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/features/activity/widgets/xp_gain_overlay.dart';

void main() {
  Widget launcher() {
    return MaterialApp(
      theme: buildPixelTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                XpGainOverlay.show(
                  context,
                  amount: 45,
                  statCode: 'STR',
                  color: PixelColors.statStr,
                );
              },
              child: const Text('MULAI'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('menampilkan +XP lalu hilang setelah animasi', (tester) async {
    await tester.pumpWidget(launcher());

    await tester.tap(find.text('MULAI'));
    await tester.pump();

    expect(find.text('+45 XP'), findsOneWidget);
    expect(find.text('STR'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('+45 XP'), findsNothing);
  });

  testWidgets('tidak menghalangi sentuhan di layar', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildPixelTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  taps++;
                  XpGainOverlay.show(
                    context,
                    amount: 10,
                    statCode: 'INT',
                    color: PixelColors.statInt,
                  );
                },
                child: const Text('MULAI'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('MULAI'));
    await tester.pump();
    await tester.tap(find.text('MULAI'));
    await tester.pump();

    expect(taps, 2);

    await tester.pumpAndSettle();
  });
}
