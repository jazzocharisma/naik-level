# Rilis v1.0.0 — Panduan Manual

## Status
- ✅ Tag `v1.0.0` sudah di-push ke GitHub
- ✅ Commit final (c518e3c) sudah di-push ke `feat/game-rules-core`
- ✅ APK release dibuat: `build/app/outputs/flutter-apk/app-release.apk` (62.6 MB)

## Langkah Upload APK ke GitHub Releases

Buka browser ke: https://github.com/jazzocharisma/naik-level/releases

1. Klik "Draft a new release"
2. Pilih tag: `v1.0.0`
3. Title: `Naik Level v1.0.0 — Real Life RPG Tracker`
4. Description:
```markdown
# Naik Level v1.0.0 — Real Life RPG Tracker

Rilis final offline-first RPG tracker untuk mencatat aktivitas, menaikkan stat, dan mencapai achievement.

## Features
- 6 stat (STR, INT, VIT, CHA, DIS, WLT) dengan XP dan level progresif
- Catat aktivitas dengan category, durasi, kesulitan, dan preview XP real-time
- Daily cap & diminishing returns, animasi +XP dan level-up
- Quest harian/mingguan/utama dengan template dan bonus DIS
- 40+ achievement dengan pop-up dan galeri koleksi
- Money tracker multi-wallet dengan budget dan kategori custom
- Recap mingguan/bulanan/all-time dengan heatmap dan timeline
- Class resolver otomatis berdasarkan stat dominan
- 12 insight rules berbasis data
- Notifikasi pengingat harian dan peringatan streak
- Tema terang/gelap, efek suara, haptic feedback
- Backup/restore JSON dan CSV

## Perubahan dari v0.4.0
- Notifikasi terjadwal dengan pengaturan jam custom
- Tema terang dengan palet pixel yang konsisten
- Integrasi audio (SFX) dan haptic feedback
- Backup/restore JSON dengan validasi skema
- Dokumentasi lengkap (architecture.md, ADR 0003-0005)
- Audit coverage: domain logic 98%+

## Cara Jalankan
```bash
flutter pub get
flutter run
```

## Tech Stack
Flutter · Dart 3 · Riverpod · Drift (SQLite) · go_router · fl_chart

## Dokumentasi
- [`README.md`](../../) — Fitur dan cara run
- [`docs/architecture.md`](../../docs/architecture.md) — Diagram arsitektur
- [`docs/PRD.md`](../../docs/PRD.md) — Product requirements lengkap
- [`docs/adr/`](../../docs/adr/) — Architecture decision records
- [`ASSETS_LICENSES.md`](../../ASSETS_LICENSES.md) — Atribusi aset

Terima kasih telah mencoba Naik Level! 🎮
```

5. Upload file: Drag `build/app/outputs/flutter-apk/app-release.apk` ke "Attach binaries"
6. Klik "Publish release"

## Alternatif: Workflow Auto-Release

Untuk rilis mendatang, buat workflow GitHub Actions yang otomatis build & release saat ada tag baru.

Buat file `.github/workflows/release.yml`:
```yaml
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build-and-release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'
      
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true
      
      - run: flutter pub get
      - run: flutter build apk --release
      
      - name: Create Release
        uses: softprops/action-gh-release@v1
        with:
          files: build/app/outputs/flutter-apk/app-release.apk
          draft: false
          prerelease: false
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

Setelah itu, setiap `git push origin vX.Y.Z` akan auto-trigger build dan rilis APK.
