/// Utilitas formatting mata uang Rupiah konsisten tanpa float (PRD F8-AC6).
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Contoh: 1250000 -> "Rp1.250.000"
  static String format(int amount) {
    final absAmount = amount.abs();
    final str = absAmount.toString();
    final reversed = str.split('').reversed.join();
    final grouped = <String>[];
    for (var i = 0; i < reversed.length; i += 3) {
      final end = (i + 3 < reversed.length) ? i + 3 : reversed.length;
      grouped.add(reversed.substring(i, end));
    }
    final formatted =
        grouped.join('.').split('').reversed.join();
    return 'Rp$formatted';
  }
}
