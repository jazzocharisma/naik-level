# ADR-0002: Ledger XP sebagai sumber kebenaran

- **Status:** Diterima
- **Tanggal:** 2026-11-20

## Konteks
XP bisa berubah karena banyak hal: log aktivitas, quest, achievement, transaksi
keuangan, dan streak. Log/transaksi juga bisa diedit atau dihapus. Kalau XP dan
level hanya disimpan sebagai satu angka, setiap edit/hapus harus "menebak"
berapa XP yang harus dikurangi — rawan XP ganda, drift, dan sulit diaudit.

## Keputusan
Setiap perubahan XP dicatat sebagai baris **append-only** di tabel `xp_events`
(`stat_key`, `amount`, `source_type`, `source_id`, `occurred_on`, `created_at`).
`stats.total_xp` dan `stats.level` hanyalah **cache** yang dihitung ulang dari
ledger di transaksi database yang sama. Menghapus log/quest = menghapus event
dengan `source_type` + `source_id` terkait, lalu hitung ulang cache.

## Alternatif yang dipertimbangkan
- **Kolom XP tunggal di tabel stat** — sederhana, tetapi edit/hapus rawan salah
  hitung dan tidak ada jejak audit.
- **Event sourcing penuh (rekalkulasi setiap baca)** — paling akurat, tetapi
  mahal untuk 5.000+ log; cache memberi kecepatan baca tanpa mengorbankan
  kebenaran.
- **Ledger + cache (dipilih)** — kebenaran ada di ledger, kecepatan ada di cache.

## Konsekuensi
- (+) XP bisa diaudit, dihitung ulang, dan dipulihkan (restore backup) dengan
  aman; menghapus log selalu konsisten.
- (+) Unit test domain tetap murni; repository hanya mengurus persistensi.
- (+) Append-only cocok dengan rencana cloud sync di Rilis 2.
- (−) Setiap penulisan XP menyentuh dua tabel dan harus dibungkus transaksi.
- (−) Butuh `recalculateAll()` untuk memperbaiki cache yang tidak sinkron.
