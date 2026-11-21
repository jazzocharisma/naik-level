# Arsitektur Naik Level

Aplikasi menggunakan variasi **Clean Architecture** ringan dengan pola **Feature-first**.

## Diagram Lapisan

```mermaid
graph TD
    subgraph UI_Layer [Lapisan Presentasi]
        Screens[Screens / Widgets]
        Notifiers[Riverpod Notifiers]
    end

    subgraph Domain_Layer [Lapisan Domain - Logika Murni]
        Entities[Entities / Value Objects]
        Calculators[XP/Level Calculators]
        Engines[Achievement/Insight Engine]
    end

    subgraph Data_Layer [Lapisan Data]
        Repos[Repositories Implementation]
        DAOs[Drift DAOs]
        DB[(SQLite / Drift)]
    end

    Screens --> Notifiers
    Notifiers --> Repos
    Notifiers --> Domain_Layer
    Repos --> DAOs
    Repos --> Domain_Layer
    DAOs --> DB
```

## Alur Data XP (Ledger Pattern)
1. **User Action**: Mencatat aktivitas di UI.
2. **Repository**: Memanggil `XpCalculator` (Domain) untuk menghitung XP efektif (daily cap).
3. **Database**: Menyimpan baris baru di tabel `xp_events` (Ledger).
4. **Cache**: Repository memperbarui tabel `stats` (Cache) agar UI bisa menampilkan level secara instan tanpa re-agregasi seluruh ledger.

## Keputusan Teknis
Daftar lengkap di [`docs/adr/`](adr/).
