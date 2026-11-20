/// Helper tanggal murni (tanpa Flutter) yang dipakai lintas lapisan.
library;

/// Kunci tanggal **lokal** `yyyy-MM-dd`, format kolom `xp_events.occurred_on`.
///
/// Hari mengikuti zona waktu perangkat (PRD F9-AC5). Waktu tetap disimpan UTC
/// di `created_at`, konversi ke lokal hanya saat membaca.
String localDateKey(DateTime dateTime) {
  final local = dateTime.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Awal hari lokal pukul 00:00.
DateTime startOfLocalDay(DateTime dateTime) {
  final local = dateTime.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Akhir hari lokal pukul 23:59:59.999.
DateTime endOfLocalDay(DateTime dateTime) {
  final local = dateTime.toLocal();
  return DateTime(local.year, local.month, local.day, 23, 59, 59, 999);
}

/// Tanggal ringkas `dd/MM/yyyy` untuk tampilan.
String formatDateId(DateTime dateTime) {
  final local = dateTime.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

/// Jam lokal `HH:mm` untuk tampilan.
String formatTimeId(DateTime dateTime) {
  final local = dateTime.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
