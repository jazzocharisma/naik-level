# ADR-0004: GoRouter untuk Navigasi Deklaratif

- **Status:** Diterima
- **Tanggal:** 2026-11-20

## Konteks
Aplikasi memerlukan sistem perutean (*routing*) yang mendukung navigasi deklaratif, penanganan parameter URL/rute secara bersih, serta proteksi rute (seperti pengecekan status onboarding).

## Keputusan
Menggunakan **GoRouter** resmi dari tim Flutter.

## Alternatif yang dipertimbangkan
- **Navigator 2.0 murni:** Terlalu rumit dan membutuhkan banyak kode boilerplate untuk menangani transisi standar.
- **Navigator 1.0 (`Navigator.push`):** Kurang fleksibel untuk URL-like routing, deep linking, dan proteksi rute terpusat.

## Konsekuensi
- **Positif:** API deklaratif yang bersih, mendukung redirection terpusat (redirect onboarding), dan mudah diuji.
- **Negatif:** Kurva belajar kecil untuk konfigurasi `GoRoute` bersarang (*nested navigation*).
