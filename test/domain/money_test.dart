import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/core/utils/currency_formatter.dart';
import 'package:naik_level/domain/entities/budget.dart';

void main() {
  group('CurrencyFormatter', () {
    test('format 0 -> Rp0', () {
      expect(CurrencyFormatter.format(0), 'Rp0');
    });

    test('format 1250000 -> Rp1.250.000', () {
      expect(CurrencyFormatter.format(1250000), 'Rp1.250.000');
    });
  });

  group('BudgetStatus', () {
    const budget = Budget(
      id: 1,
      categoryId: 1,
      month: '2026-11',
      limitAmount: 1000000,
    );

    test('dibawah 75% -> safe', () {
      const status = BudgetStatus(
        budget: budget,
        spent: 700000,
        categoryName: 'Makan',
      );
      expect(status.level, BudgetLevel.safe);
      expect(status.ratio, 0.7);
    });

    test('antara 75% - 100% -> warning', () {
      const status = BudgetStatus(
        budget: budget,
        spent: 850000,
        categoryName: 'Makan',
      );
      expect(status.level, BudgetLevel.warning);
    });

    test('diatas 100% -> over', () {
      const status = BudgetStatus(
        budget: budget,
        spent: 1050000,
        categoryName: 'Makan',
      );
      expect(status.level, BudgetLevel.over);
    });
  });
}
