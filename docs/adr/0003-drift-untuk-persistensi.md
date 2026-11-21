# ADR-0003: Drift SQLite untuk Persistensi Offline-First

- **Status:** Diterima
- **Tanggal:** 2026-11-20

## Konteks
Aplikasi **Naik Level** beroperasi dengan prinsip *offline-first* dan memerlukan basis data lokal yang kuat untuk menyimpan profil karakter, log aktivitas, quest, achievement, transaksi keuangan, dan pengaturan aplikasi secara reaktif.

## Keputusan
Menggunakan **Drift** (sebelumnya Moor) sebagai ORM/query builder SQLite untuk Flutter.

## Alternatif yang dipertimbangkan
- **Hive:** Cepat dan mudah, tetapi kurang cocok untuk relasi tabel kompleks (seperti ledger XP, foreign key kategori, dan agregasi rekap).
- **Isar:** Performa tinggi, tetapi saat ini Drift lebih stabil dan matang dalam dukungan migrasi skema relasional di ekosistem Flutter.
- **sqflite murni:** Terlalu banyak boilerplate SQL mentah dan rentan error saat perubahan skema.

## Konsekuensi
- **Positif:** Type-safe, mendukung Stream secara reaktif (sangat cocok untuk Riverpod), migrasi skema terstruktur (`migration` API).
- **Negatif:** Membutuhkan step `build_runner` untuk kode generator.
