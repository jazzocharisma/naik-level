# Checklist rilis APK v0.1.0 (MVP)

Selebuh:
1. `dart format lib test`
2. `flutter analyze` (tanpa warning)
3. `flutter test` (100% lulus)
4. **Smoke test on device** — install aplikasi, buka, buka radar & daftar stat,
   catat log aktivitas, cek level-up, buka Riwayat & Detail Stat.
5. Build Android APK release: `flutter build apk --release`
6. Siapkan paket & deskripsi rilis (lihat bagian “Deskripsi release”)
7. `git tag -a v0.1.0 -m "v0.1.0" && git push origin v0.1.0`
8. Buat GitHub Release dengan APK + deskripsi rilis.
9. Update `ASSETS_LICENSES.md` bila ada asset baru.

Deskripsi release (tulis ke GitHub Releases):

```
# Naik Level MVP v0.1.0

RPG tracker berbasis fisik (naik level berdasarkan real activity log).

- Pilihan 6 stat (STR, INT, VIT, CHA, DIS, WLT), XP dan level tiap stat.
- 20 kategori aktivitas bawaan; preview XP real-time saat catat.
- Daily cap + diminishing returns, animasi +XP dan dialog level-up.
- Riwayat aktivitas: lihat log, filter tanggal/stat, edit, dan hapus.
- Detail stat: grafik XP 30 hari dan log terbaru.

*Didukung oleh foundation era: onboarding & pembuatan karakter.*
```
