import 'package:naik_level/domain/entities/money_category.dart';

/// Kategori uang bawaan aplikasi (PRD F8-AC3).
const defaultMoneyCategories = <({String name, TransactionKind kind, String icon})>[
  // Expense
  (name: 'Makan & Minum', kind: TransactionKind.expense, icon: 'restaurant'),
  (name: 'Transportasi', kind: TransactionKind.expense, icon: 'directions_bus'),
  (name: 'Belanja', kind: TransactionKind.expense, icon: 'shopping_bag'),
  (name: 'Tagihan & Utilitas', kind: TransactionKind.expense, icon: 'receipt_long'),
  (name: 'Hiburan', kind: TransactionKind.expense, icon: 'sports_esports'),
  (name: 'Kesehatan', kind: TransactionKind.expense, icon: 'medical_services'),
  (name: 'Pendidikan', kind: TransactionKind.expense, icon: 'school'),
  (name: 'Tabungan / Investasi', kind: TransactionKind.expense, icon: 'savings'),
  (name: 'Lain-lain', kind: TransactionKind.expense, icon: 'more_horiz'),

  // Income
  (name: 'Gaji', kind: TransactionKind.income, icon: 'payments'),
  (name: 'Bonus / THR', kind: TransactionKind.income, icon: 'card_giftcard'),
  (name: 'Freelance / Proyek', kind: TransactionKind.income, icon: 'laptop_mac'),
  (name: 'Investasi / Dividen', kind: TransactionKind.income, icon: 'trending_up'),
  (name: 'Hadiah', kind: TransactionKind.income, icon: 'redeem'),
  (name: 'Pendapatan Lain', kind: TransactionKind.income, icon: 'attach_money'),
];
