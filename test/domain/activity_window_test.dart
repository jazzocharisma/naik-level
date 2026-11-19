import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/activity_window.dart';

void main() {
  final now = DateTime(2026, 11, 20, 15, 30);

  bool allowed(DateTime loggedAt) =>
      ActivityWindow.isAllowed(loggedAt: loggedAt, now: now);

  test('hari ini diizinkan', () {
    expect(allowed(now), isTrue);
    expect(allowed(DateTime(2026, 11, 20, 0, 1)), isTrue);
  });

  test('tepat 7 hari ke belakang masih diizinkan', () {
    expect(allowed(DateTime(2026, 11, 13, 23, 59)), isTrue);
    expect(allowed(DateTime(2026, 11, 13, 0, 0)), isTrue);
  });

  test('8 hari ke belakang ditolak', () {
    expect(allowed(DateTime(2026, 11, 12, 23, 59)), isFalse);
  });

  test('masa depan ditolak', () {
    expect(allowed(DateTime(2026, 11, 21, 0, 0)), isFalse);
    expect(allowed(DateTime(2026, 12, 1)), isFalse);
  });

  test('batas melintasi pergantian bulan', () {
    final endOfMonth = DateTime(2026, 12, 2, 10);

    expect(
      ActivityWindow.isAllowed(
        loggedAt: DateTime(2026, 11, 25, 8),
        now: endOfMonth,
      ),
      isTrue,
    );
    expect(
      ActivityWindow.isAllowed(
        loggedAt: DateTime(2026, 11, 24, 8),
        now: endOfMonth,
      ),
      isFalse,
    );
  });
}
