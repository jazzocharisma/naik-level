# Changelog

Format mengikuti [Keep a Changelog](https://keepachangelog.com/) dan [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Struktur repositori awal, lint, CI, dokumentasi PRD.
- Konfigurasi game, kalkulator level, dan kalkulator XP dengan unit test.
- Repository XP berbasis ledger `xp_events` + cache `stats`, `Clock`
  injectable, dan ADR-0002.
- Onboarding 3 halaman tutorial (bisa dilewati), pembuatan karakter dengan
  6 avatar pixel programatik, dan edit nama/avatar di Profil.
- Status screen (F2): kartu karakter (level & XP global, title), radar chart
  hexagon 6 stat, daftar stat dengan progress bar beranimasi, dan ringkasan
  streak/quest.
- Kategori aktivitas bawaan (20), skema v2 `activity_categories` +
  `activity_logs` dengan migrasi, dan `ActivityRepository` yang mencatat log,
  menerapkan daily cap/diminishing returns, serta menghitung ulang XP.
- Form catat aktivitas (bottom sheet): pilih kategori, durasi, kesulitan,
  catatan, tanggal (maksimal 7 hari ke belakang), preview XP real-time, dan
  snackbar `+XP` di Home.
- Animasi `+XP` melayang setelah log tersimpan dan dialog level-up beranimasi
  saat level stat naik (`ActivityLogResult` membawa kondisi sebelum/sesudah).
- Halaman Riwayat Aktivitas: daftar log terbaru, filter tanggal & stat, serta
  hapus log dengan konfirmasi (ledger dikoreksi dan cache stat dihitung ulang).
- Edit log aktivitas dari Riwayat: form terisi otomatis, preview XP mengabaikan
  XP log lama agar daily cap tidak terhitung dua kali.
- Halaman detail stat (F3-AC2): XP total/level, grafik XP 30 hari per stat,
  serta keterangan log terbaru — buka dari Radar atau daftar STAT di Home.
