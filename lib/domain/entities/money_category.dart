/// Jenis transaksi (PRD F8-AC1).
enum TransactionKind { income, expense, transfer }

/// Kategori transaksi (PRD F8-AC3).
class MoneyCategory {
  const MoneyCategory({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    this.isCustom = false,
  });

  final int id;
  final String name;
  final TransactionKind kind;
  final String icon;
  final bool isCustom;
}
