import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/utils/date_utils.dart';

void main() {
  group('localDateKey', () {
    test('memberi padding bulan dan tanggal', () {
      expect(localDateKey(DateTime(2026, 1, 2)), '2026-01-02');
      expect(localDateKey(DateTime(2026, 12, 25, 23, 59)), '2026-12-25');
    });

    test('mengikuti tanggal lokal dari waktu UTC', () {
      final utc = DateTime.utc(2026, 10, 6, 12);
      final local = utc.toLocal();
      final expected =
          '${local.year.toString().padLeft(4, '0')}-'
          '${local.month.toString().padLeft(2, '0')}-'
          '${local.day.toString().padLeft(2, '0')}';

      expect(localDateKey(utc), expected);
    });
  });

  test('startOfLocalDay membuang jam, menit, dan detik', () {
    final result = startOfLocalDay(DateTime(2026, 10, 6, 23, 45, 12));

    expect(result, DateTime(2026, 10, 6));
    expect(result.hour, 0);
    expect(result.minute, 0);
    expect(result.second, 0);
  });

  test('formatDateId memberi dd/MM/yyyy', () {
    expect(formatDateId(DateTime(2026, 1, 2)), '02/01/2026');
  });

  test('formatTimeId memberi HH:mm dengan padding', () {
    expect(formatTimeId(DateTime(2026, 1, 2, 7, 5)), '07:05');
    expect(formatTimeId(DateTime(2026, 1, 2, 23, 59)), '23:59');
  });
}
