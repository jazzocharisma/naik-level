import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Melepas widget tree dan menjalankan timer pembatalan stream Drift.
///
/// `flutter_test` memeriksa timer yang tersisa setelah tree dibuang. Drift
/// menjadwalkan `Timer.run` saat stream query dibatalkan, jadi timer itu harus
/// diberi kesempatan berjalan sebelum test selesai.
Future<void> disposeWidgetTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}
