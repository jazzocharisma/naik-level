import 'package:naik_level/domain/entities/money_category.dart';

/// Satu entri transaksi keuangan (PRD F8-AC1).
class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.kind,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    this.toWalletId,
    this.note,
    required this.occurredAt,
  });

  final int id;
  final TransactionKind kind;

  /// Nominal dalam Rupiah (integer, non-negatif).
  final int amount;
  final int categoryId;
  final int walletId;

  /// Hanya untuk [TransactionKind.transfer].
  final int? toWalletId;
  final String? note;
  final DateTime occurredAt;
}
