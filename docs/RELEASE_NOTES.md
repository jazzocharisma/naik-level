# Release Notes — v0.1.0 (MVP)

Due: 2026-11-20 — Tag: `v0.1.0`

## 🎉 Naik Level MVP v0.1.0 — Real RPG Tracker

A physical-progress RPG tracker: XP & level per stat earned by real activity logs.

### Features
- **6 stats** (STR, INT, VIT, CHA, DIS, WLT) with XP and level progression.
- **20 default activity categories**; live XP preview when logging.
- **Daily cap + diminishing returns**, floating +XP animation & **level-up dialog**.
- **Riwayat Aktivitas**: view logs, filter by date/stat, **edit**, and **delete**
  (ledger auto-corrected, stat cache recalculated).
- **Stat detail page** (F3-AC2): total XP, 30-day XP graph, recent activities —
  from Radar & the STAT list on Home.
- Activity logging can go back up to **7 days** (PRD F4-AC6).

## Prep for GitHub Release (todo saat publishing)

- [x] `flutter analyze` — no issues
- [x] `flutter test` — 172/172 passed (Weeks 1–3)
- [x] Tag `v0.1.0` pushed (`git push origin v0.1.0`)
- [x] APK built: `build/app/outputs/flutter-apk/app-release.apk` (57.9 MB)
- [ ] Upload APK + publish Release — per `docs/RELEASE.md` checklist.

## Later
Quest, Achievement & Streak (Minggu 4+), v0.2.0, Money Tracker (Minggu 5) — see `docs/PRD.md`.
