# Changelog

Format mengikuti [Keep a Changelog](https://keepachangelog.com/) dan [Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-11-20 — MVP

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
  catatan, tanggal (maksimal 7 hari ke belakang), preview XP real-time,
  animasi `+XP` & dialog level-up.
- Riwayat Aktivitas: daftar log, filter tanggal/stat, edit log, dan hapus
  log dengan koreksi ledger.
- Halaman detail stat (F3-AC2): XP total/level, grafik XP 30 hari per stat,
  dan keterangan log terbaru (dari Radar & daftar STAT di Home).

---

## [Unreleased]

### Added
- **Streak (F9)**: kalkulator streak + freeze mingguan (maks. 2), bonus XP
  +5% per 7 hari (maks. +25%), tabel `streak_state` (schema v3), dan
  sinkronisasi otomatis dari log aktivitas.
- **Quest system (F6)**: tiga tipe misi (Daily/Weekly/Main), quest manual &
  17 template bawaan, selesaikan misi → XP ke stat + bonus DIS, progress
  substeps Main Quest (schema v4).
- **Achievement system (F7)**: 14+ achievement dengan rarity (common, rare,
  epic, legendary), `AchievementEngine` evaluasi kondisi (streak, level stat,
  total aktivitas), tabel `achievement_unlocks` (schema v5), pop-up pixel art
  saat terbuka, dan halaman galeri Achievement (terkunci tampil sebagai ???).
- Kartu streak & quest di Home kini menampilkan data nyata (streak hari ini
  dan progress quest harian).
- Achievement otomatis dievaluasi setelah menyimpan log aktivitas.

### Changed
- Template quest ditulis ulang agar sesuai contoh PRD 7.5 (Daily 20-50,
  Weekly 80-200, Main 300-1.000 XP) dan substep Main Quest lebih jelas.
- Konstanta bonus streak, freeze, dan reward DIS quest dipindah ke
  `GameConfig`.

### Fixed
- Quest tidak bisa lagi memberi XP ganda: penyelesaian divalidasi terhadap
  periode (harian/mingguan/sekali), deadline, dan kelengkapan substep Main.
- Bonus DIS quest kini **+10 XP flat** sesuai PRD 7.5 (sebelumnya 10% reward).
- Batas maksimal **5 quest ber-XP per hari** (PRD 7.5) diterapkan.
- Menghapus rute `/stat` yang terdaftar dua kali di router.

