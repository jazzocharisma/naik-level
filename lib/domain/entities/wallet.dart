/// Jenis dompet/akun (PRD F8-AC2).
enum WalletType { cash, bank, ewallet, savings }

extension WalletTypeLabel on WalletType {
  String get typeName => switch (this) {
        WalletType.cash => 'Tunai',
        WalletType.bank => 'Bank',
        WalletType.ewallet => 'E-Wallet',
        WalletType.savings => 'Tabungan',
      };
}

/// Dompet/akun keuangan milik pengguna.
class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.icon,
    required this.currentBalance,
  });

  final int id;
  final String name;
  final WalletType type;

  /// Saldo awal saat dompet dibuat (Rupiah, integer).
  final int initialBalance;
  final String icon;

  /// Saldo sekarang = initialBalance + sum(income) - sum(expense) ± transfer.
  final int currentBalance;

  String get typeName => switch (type) {
        WalletType.cash => 'Tunai',
        WalletType.bank => 'Bank',
        WalletType.ewallet => 'E-Wallet',
        WalletType.savings => 'Tabungan',
      };
}
