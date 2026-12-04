/// Total pengeluaran per bulan untuk tren bulanan (PRD F8-AC5).
class MonthlySpending {
  const MonthlySpending({
    required this.month,
    required this.totalExpense,
  });

  final String month; // format yyyy-MM
  final int totalExpense;
}