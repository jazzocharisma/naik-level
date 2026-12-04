# ⚔️ Naik Level — Real Life RPG Tracker

> *"Hidupmu adalah game. Naikkan levelnya."*

[![CI](https://github.com/jazzocharisma/naik-level/actions/workflows/ci.yml/badge.svg)](https://github.com/jazzocharisma/naik-level/actions/workflows/ci.yml)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84)
![Flutter](https://img.shields.io/badge/Flutter-stable-02569B)
![License](https://img.shields.io/badge/license-MIT-blue)

**Naik Level** mengubah kehidupan nyata menjadi RPG. Catat aktivitas (olahraga, belajar, tidur,
networking, menabung), dapatkan XP, naikkan 6 stat karakter, buka achievement, dan pantau
keuangan — semuanya offline-first dengan gaya pixel art.

> 🚧 **Status:** Rilis 1 finalisasi — Minggu 8 (coverage, dokumentasi, APK release).

<!-- TODO (Minggu 8): GIF demo + screenshot -->

## Fitur (Rilis 1)

- Karakter & 6 stat: STR, INT, VIT, CHA, DIS, WLT
- Activity log, XP, level, daily cap & diminishing returns
- Riwayat aktivitas (filter, edit, hapus) + halaman detail stat
- Streak + freeze dengan bonus XP, serta kartu streak/quest di Home
- Quest harian/mingguan/utama + 15+ template, bonus DIS
- Achievement system (14+ achievement, pop-up, galeri)
- Money tracker (dompet, kategori, transaksi, transfer)
- Recap mingguan/bulanan/all-time + class otomatis + insight berbasis aturan
- Backup/restore JSON, notifikasi, efek suara & haptic, tema terang

Detail lengkap: [`docs/PRD.md`](docs/PRD.md)

## Tech Stack

Flutter · Dart 3 · Riverpod · Drift (SQLite) · go_router · fl_chart

## Arsitektur

Feature-first + Clean Architecture ringan. Folder `lib/domain/` berisi logika murni
(tanpa Flutter) sehingga seluruh aturan game bisa di-unit-test.
Lihat [`docs/architecture.md`](docs/architecture.md) untuk diagram detail dan [`docs/adr/`](docs/adr/) untuk catatan keputusan teknis.

```mermaid
graph LR
    UI[UI/Widgets] --> Prov[Providers]
    Prov --> Domain[Domain/Logic]
    Prov --> Repo[Repositories]
    Repo --> DB[(Drift/SQLite)]
    Repo --> Domain
```


## Menjalankan

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter analyze
flutter test --coverage
```

## Roadmap

- [x] Minggu 1 — Fondasi
- [x] Minggu 2 — Karakter, Stats, XP
- [x] Minggu 3 — Activity Log → MVP v0.1.0
- [x] Minggu 4 — Streak, Quest, Achievement ✅
- [x] Minggu 5 — Money Tracker (v0.3.0) ✅
- [x] Minggu 6 — Recap, Class, Insight (v0.4.0) ✅
- [x] Minggu 7 — Polish & Sistem
- [ ] Rilis 1 (v1.0.0) — Minggu 8
- [ ] Rilis 2 — Backend, AI Coach, cloud sync, Health Connect, widget

## Kredit Aset

Lihat [`ASSETS_LICENSES.md`](ASSETS_LICENSES.md).

## Lisensi

[MIT](LICENSE)
