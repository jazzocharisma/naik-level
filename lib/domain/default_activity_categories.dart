import 'package:naik_level/domain/entities/stat_key.dart';

/// Satu kategori bawaan (PRD F4-AC4) sebelum masuk database.
class DefaultActivityCategory {
  const DefaultActivityCategory({
    required this.name,
    required this.stat,
    required this.xpRate,
    required this.icon,
  });

  final String name;
  final StatKey stat;
  final double xpRate;

  /// Kunci ikon, dipetakan ke `IconData` di lapisan presentasi.
  final String icon;
}

/// ±20 kategori bawaan yang dipetakan ke stat.
///
/// DIS sengaja tidak punya kategori manual: stat Discipline hanya bertambah
/// dari streak dan quest tepat waktu (PRD F3-AC3). WLT tetap punya kategori
/// manual untuk kebiasaan finansial sehari-hari, di samping XP otomatis dari
/// money tracker (PRD F3-AC4).
const List<DefaultActivityCategory> defaultActivityCategories = [
  // STR
  DefaultActivityCategory(
    name: 'Latihan Beban',
    stat: StatKey.str,
    xpRate: 1.5,
    icon: 'gym',
  ),
  DefaultActivityCategory(
    name: 'Lari',
    stat: StatKey.str,
    xpRate: 1.3,
    icon: 'run',
  ),
  DefaultActivityCategory(
    name: 'Yoga',
    stat: StatKey.str,
    xpRate: 0.8,
    icon: 'yoga',
  ),
  DefaultActivityCategory(
    name: 'Olahraga Ringan',
    stat: StatKey.str,
    xpRate: 0.7,
    icon: 'sports',
  ),
  // INT
  DefaultActivityCategory(
    name: 'Belajar',
    stat: StatKey.intelligence,
    xpRate: 1.3,
    icon: 'study',
  ),
  DefaultActivityCategory(
    name: 'Membaca',
    stat: StatKey.intelligence,
    xpRate: 1.0,
    icon: 'book',
  ),
  DefaultActivityCategory(
    name: 'Kursus Online',
    stat: StatKey.intelligence,
    xpRate: 1.4,
    icon: 'laptop',
  ),
  DefaultActivityCategory(
    name: 'Menulis',
    stat: StatKey.intelligence,
    xpRate: 1.1,
    icon: 'write',
  ),
  // VIT
  DefaultActivityCategory(
    name: 'Tidur Cukup',
    stat: StatKey.vit,
    xpRate: 0.9,
    icon: 'sleep',
  ),
  DefaultActivityCategory(
    name: 'Minum Air',
    stat: StatKey.vit,
    xpRate: 0.5,
    icon: 'water',
  ),
  DefaultActivityCategory(
    name: 'Makan Sehat',
    stat: StatKey.vit,
    xpRate: 0.8,
    icon: 'food',
  ),
  DefaultActivityCategory(
    name: 'Jalan Kaki',
    stat: StatKey.vit,
    xpRate: 0.6,
    icon: 'walk',
  ),
  // CHA
  DefaultActivityCategory(
    name: 'Networking',
    stat: StatKey.cha,
    xpRate: 1.3,
    icon: 'network',
  ),
  DefaultActivityCategory(
    name: 'Presentasi',
    stat: StatKey.cha,
    xpRate: 1.4,
    icon: 'presentation',
  ),
  DefaultActivityCategory(
    name: 'Ngobrol dengan Keluarga',
    stat: StatKey.cha,
    xpRate: 0.8,
    icon: 'family',
  ),
  DefaultActivityCategory(
    name: 'Organisasi',
    stat: StatKey.cha,
    xpRate: 1.2,
    icon: 'group',
  ),
  // WLT
  DefaultActivityCategory(
    name: 'Menabung',
    stat: StatKey.wlt,
    xpRate: 1.0,
    icon: 'savings',
  ),
  DefaultActivityCategory(
    name: 'Catat Pengeluaran',
    stat: StatKey.wlt,
    xpRate: 0.6,
    icon: 'receipt',
  ),
  DefaultActivityCategory(
    name: 'Belajar Investasi',
    stat: StatKey.wlt,
    xpRate: 1.2,
    icon: 'invest',
  ),
  DefaultActivityCategory(
    name: 'Bandingkan Harga',
    stat: StatKey.wlt,
    xpRate: 0.5,
    icon: 'cart',
  ),
];
