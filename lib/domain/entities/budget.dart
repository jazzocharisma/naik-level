/// Budget bulanan per kategori pengeluaran (PRD F8-AC4).
class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.month,
    required this.limitAmount,
  });

  final int id;
  final int categoryId;

  /// Format `yyyy-MM` (mis. `2026-11`).
  final String month;

  /// Batas pengeluaran bulan itu dalam Rupiah.
  final int limitAmount;
}

/// Status penggunaan budget dalam satu bulan.
class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.spent,
    required this.categoryName,
  });

  final Budget budget;
  final int spent;
  final String categoryName;

  double get ratio => budget.limitAmount == 0 ? 0 : spent / budget.limitAmount;

  /// < 0.75 → green; 0.75 - 1.0 → yellow; > 1.0 → red
  BudgetLevel get level => ratio < 0.75
      ? BudgetLevel.safe
      : ratio <= 1.0
          ? BudgetLevel.warning
          : BudgetLevel.over;
}

enum BudgetLevel { safe, warning, over }
