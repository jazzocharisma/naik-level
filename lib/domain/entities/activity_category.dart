import 'package:naik_level/domain/entities/stat_key.dart';

/// Kategori aktivitas yang tersimpan di tabel `activity_categories` (PRD F4).
class ActivityCategory {
  const ActivityCategory({
    required this.id,
    required this.name,
    required this.stat,
    required this.xpRate,
    required this.icon,
    required this.isCustom,
  });

  final int id;
  final String name;
  final StatKey stat;

  /// XP per menit sebelum pengali kesulitan & streak (PRD 7.3).
  final double xpRate;

  /// Kunci ikon (mis. `gym`), dipetakan ke `IconData` di UI.
  final String icon;

  final bool isCustom;
}
