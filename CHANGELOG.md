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

## [0.4.0] - 2026-11-20 — Recap, Class, Insight

### Added
- **Recap mingguan/bulanan/all-time (F10):** agregasi XP, aktivitas, quest, achievement, dan transaksi finansial per periode. `RecapRepository` dengan heatmap aktivitas 12 minggu (GitHub-style), timeline milestone (achievement + main quest selesai).
- **Class Resolver (F11):** sistem kelas otomatis berdasarkan stat dominan (Warrior/Scholar/Paladin/Bard/Monk/Merchant/Adventurer), dengan perubahan class memicu pop-up notifikasi.
- **Insight Engine (F12):** 12 aturan insight berbasis data (stat growth, neglected stat, budget warning, peak productivity day, streak milestone, savings ratio, daily quests cleared, high difficulty, recent achievement, well-rounded hero), dengan dedup 3 hari sehingga insight tidak terulang. `InsightRepository` mengelola data yang sudah ditampilkan.
- Insight aktif ditampilkan di Home screen (max 2 insight) dan Recap dengan ikon kategori.
- Recap Card sharing (F10-AC5): modal dengan tombol "SALIN TEKS RECAP" yang menghasilkan teks shareable format Instagram/Twitter.
- Tabel `InsightsShown` untuk tracking insight yang sudah ditampilkan (schema v7).
- Provider `activeInsightsProvider` untuk mengakses insight dengan automatic dedup.

### Changed
- `RecapPeriod` entity diperluas dengan field `dailyActivityCounts` (peta tanggal→jumlah aktivitas) dan `milestones` (List<TimelineMilestone>).
- Home screen terintegrasi dengan insight widget via Consumer pattern, memanfaatkan `activeInsightsProvider`.

### Fixed
- Bug di `InsightRepository._sumTransactionsInMonth` dengan type hint `fold<int>` untuk menghindari type mismatch.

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

