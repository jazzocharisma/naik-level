import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/domain/entities/streak.dart';
import 'package:naik_level/domain/streak_calculator.dart';

class _K {
  static const cal = StreakCalculator();
  static DateTime d(int day) => DateTime(2026, 10, day);
}

void main() {
  group('StreakCalculator.applyActivity', () {
    test('state null → menghasilkan streak 1 di hari aktivitas', () {
      final result = _K.cal.applyActivity(null, _K.d(6));

      expect(result!.currentDays, 1);
      expect(result.lastRecordedDate, _K.d(6));
    });

    test('aktivitas hari berikutnya menambah streak', () {
      final s1 = _K.cal.applyActivity(null, _K.d(6));
      final s2 = _K.cal.applyActivity(s1, _K.d(7));

      expect(s2!.currentDays, 2);
      expect(s2.lastRecordedDate, _K.d(7));
    });

    test('aktivitas berulang di hari sama tidak mengubah anything', () {
      final s1 = _K.cal.applyActivity(null, _K.d(6));
      final s2 = _K.cal.applyActivity(s1, _K.d(6));

      expect(s2, same(s1));
    });

    test('aktivitas sebelum lastRecordedDate tidak berdampak', () {
      final s1 = _K.cal.applyActivity(null, _K.d(6));
      final s2 = _K.cal.applyActivity(s1, _K.d(5));

      expect(s2, same(s1));
    });

    test('jeda 1 hari jika ada freeze: streak tambah tanpa memakai freeze', () {
      final s1 = _K.cal
          .applyActivity(null, _K.d(6))!
          .copyWith(
            unusedFreezes: 1,
            lastFreezeWeek: StreakCalculator.weekKey(_K.d(6)),
          );
      // Aktivitas selanjutnya (gap 1): streak bertambah, freeze tidak habis.
      final s2 = _K.cal.applyActivity(s1, _K.d(7));

      expect(s2!.currentDays, 2);
      expect(s2.unusedFreezes, 1);
      expect(s2.lastRecordedDate, _K.d(7));
    });

    test('jeda > 1 hari jika masih ada freeze 2 → reset streak ke 1', () {
      final s1 = _K.cal
          .applyActivity(null, _K.d(6))!
          .copyWith(
            unusedFreezes: 2,
            lastFreezeWeek: StreakCalculator.weekKey(_K.d(6)),
          );
      final s2 = _K.cal.applyActivity(s1, _K.d(8));

      expect(s2!.currentDays, 2);
      expect(s2.unusedFreezes, 1);
    });

    test('jeda > 1 hari tanpa freeze → reset ke 1', () {
      final s1 = _K.cal.applyActivity(null, _K.d(6));
      final s2 = _K.cal.applyActivity(s1, _K.d(8));

      expect(s2!.currentDays, 1);
      expect(s2.lastRecordedDate, _K.d(8));
    });

    test('backdate ulang sebelum lastRecorded tidak masuk streak', () {
      final s1 = _K.cal.applyActivity(null, _K.d(10));
      final s2 = _K.cal.applyActivity(s1, _K.d(9));

      expect(s2, same(s1));
    });
  });

  group('StreakCalculator.applyFreezeRefill', () {
    test('refill jatah freeze per minggu baru (kap 2)', () {
      final s1 = Streak(
        currentDays: 3,
        lastRecordedDate: _K.d(6),
        unusedFreezes: 0,
        lastFreezeWeek: 0, // minggu lamanya (30 Sept 2026)
      );

      final refilled = _K.cal.applyFreezeRefill(s1, _K.d(13));
      expect(refilled.unusedFreezes, 1);
      expect(refilled.lastFreezeWeek, StreakCalculator.weekKey(_K.d(13)));

      // Minggu berikutnya: refill lagi kap 2.
      final refilled2 = _K.cal.applyFreezeRefill(refilled, _K.d(20));
      expect(refilled2.unusedFreezes, 2);
      expect(refilled2.lastFreezeWeek, StreakCalculator.weekKey(_K.d(20)));
    });

    test('tidak refill saat sudah cap atau same week', () {
      final full = Streak(
        currentDays: 3,
        lastRecordedDate: _K.d(6),
        unusedFreezes: 2,
        lastFreezeWeek: 99,
      );
      expect(_K.cal.applyFreezeRefill(full, _K.d(13)), same(full));

      final today = Streak(
        currentDays: 3,
        lastRecordedDate: _K.d(6),
        unusedFreezes: 0,
        lastFreezeWeek: StreakCalculator.weekKey(_K.d(6)),
      );
      expect(_K.cal.applyFreezeRefill(today, _K.d(7)), same(today));
    });
  });

  group('StreakCalculator.bonusPercent & bonusXp', () {
    test('persentase cap 25, increase 5% per 7 hari', () {
      expect(_K.cal.bonusPercent(0), 0);
      expect(_K.cal.bonusPercent(3), 0);
      expect(_K.cal.bonusPercent(7), 5);
      expect(_K.cal.bonusPercent(10), 5);
      expect(_K.cal.bonusPercent(14), 10);
      expect(_K.cal.bonusPercent(35), 25);
      expect(_K.cal.bonusPercent(100), 25);
    });

    test('bonus XP dihitung dari base XP', () {
      expect(_K.cal.bonusXp(90, 7), 94); // +5%
      expect(_K.cal.bonusXp(90, 14), 99); // +10%
      expect(_K.cal.bonusXp(90, 0), 90);
    });
  });

  group('StreakCalculator.weekKey', () {
    test('key minggu naik per 7 hari', () {
      expect(
        StreakCalculator.weekKey(_K.d(13)),
        StreakCalculator.weekKey(_K.d(6)) + 1,
      );
      expect(
        StreakCalculator.weekKey(_K.d(6)),
        lessThan(StreakCalculator.weekKey(_K.d(13))),
      );
    });

    test('key minggu sama atau baru', () {
      expect(
        StreakCalculator.weekKey(_K.d(6)),
        lessThan(StreakCalculator.weekKey(_K.d(13))),
      );
    });
  });
}
