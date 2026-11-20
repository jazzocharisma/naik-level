import 'package:flutter/material.dart';

/// Memetakan kunci ikon dompet ke ikon Flutter.
IconData iconForWallet(String iconKey) {
  return switch (iconKey) {
    'account_balance_wallet' => Icons.account_balance_wallet,
    'account_balance' => Icons.account_balance,
    'credit_card' => Icons.credit_card,
    'payments' => Icons.payments,
    'savings' => Icons.savings,
    _ => Icons.account_balance_wallet,
  };
}

/// Memetakan kunci ikon kategori uang ke ikon Flutter.
IconData iconForMoneyCategory(String iconKey) {
  return switch (iconKey) {
    'restaurant' => Icons.restaurant,
    'directions_bus' => Icons.directions_bus,
    'shopping_bag' => Icons.shopping_bag,
    'receipt_long' => Icons.receipt_long,
    'sports_esports' => Icons.sports_esports,
    'medical_services' => Icons.medical_services,
    'school' => Icons.school,
    'savings' => Icons.savings,
    'payments' => Icons.payments,
    'card_giftcard' => Icons.card_giftcard,
    'laptop_mac' => Icons.laptop_mac,
    'trending_up' => Icons.trending_up,
    'redeem' => Icons.redeem,
    'attach_money' => Icons.attach_money,
    'flight' => Icons.flight,
    'pets' => Icons.pets,
    'local_cafe' => Icons.local_cafe,
    'fitness_center' => Icons.fitness_center,
    'more_horiz' => Icons.more_horiz,
    _ => Icons.shopping_bag,
  };
}
