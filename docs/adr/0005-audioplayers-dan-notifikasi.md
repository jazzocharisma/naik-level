# ADR-0005: Audioplayers & Flutter Local Notifications untuk Sistem Polish

- **Status:** Diterima
- **Tanggal:** 2026-11-20

## Konteks
PRD bagian F13 (Notifikasi), F15 (Pengaturan), dan F16 (Audio & Haptic) mewajibkan adanya sistem umpan balik audio retro, respons haptik taktil, serta pengingat harian terjadwal agar pengalaman RPG terasa imersif.

## Keputusan
Menggunakan paket **audioplayers** untuk pemutaran efek suara WAV, **flutter_local_notifications** bersama **timezone** untuk penjadwalan pengingat harian, dan `HapticFeedback` bawaan Flutter.

## Alternatif yang dipertimbangkan
- **just_audio:** Lebih kuat untuk streaming audio panjang, tetapi `audioplayers` lebih ringan dan cukup untuk SFX pendek berukuran kecil.
- **alarm / workmanager:** Terlalu kompleks untuk sekadar notifikasi lokal harian terjadwal di perangkat offline.

## Konsekuensi
- **Positif:** Integrasi mudah dengan aset lokal, dukungan lintas platform, dan kontrol penuh melalui preferensi pengguna di database.
- **Negatif:** Memerlukan konfigurasi permission native di Android (`POST_NOTIFICATIONS`).
