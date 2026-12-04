import 'package:naik_level/domain/entities/stat_key.dart';

/// Definisi Kelas RPG Karakter (PRD 7.7).
class RpgClass {
  const RpgClass({
    required this.id,
    required this.name,
    required this.titleIndonesian,
    required this.description,
    this.primaryStat,
    required this.iconCode,
  });

  final String id;
  final String name;
  final String titleIndonesian;
  final String description;
  final StatKey? primaryStat;
  final String iconCode;
}

/// Resolver untuk menentukan kelas karakter berdasarkan pembagian total XP (PRD 7.7).
class ClassResolver {
  const ClassResolver._();

  static const RpgClass newbie = RpgClass(
    id: 'newbie',
    name: 'Newbie',
    titleIndonesian: 'Pemula',
    description: 'Petualang baru yang baru memulai perjalanan (XP < 300).',
    primaryStat: null,
    iconCode: 'seedling',
  );

  static const RpgClass warrior = RpgClass(
    id: 'warrior',
    name: 'Warrior',
    titleIndonesian: 'Ksatria Besi',
    description: 'Fokus pada kekuatan fisik dan latihan rutin (STR >= 25%).',
    primaryStat: StatKey.str,
    iconCode: 'swords',
  );

  static const RpgClass scholar = RpgClass(
    id: 'scholar',
    name: 'Scholar',
    titleIndonesian: 'Cendekiawan',
    description: 'Fokus pada pengetahuan dan pembelajaran (INT >= 25%).',
    primaryStat: StatKey.intelligence,
    iconCode: 'book',
  );

  static const RpgClass paladin = RpgClass(
    id: 'paladin',
    name: 'Paladin',
    titleIndonesian: 'Ksatria Suci',
    description: 'Fokus pada kesehatan raga, vitalitas, dan daya tahan (VIT >= 25%).',
    primaryStat: StatKey.vit,
    iconCode: 'shield',
  );

  static const RpgClass bard = RpgClass(
    id: 'bard',
    name: 'Bard',
    titleIndonesian: 'Penyair Sosial',
    description: 'Fokus pada relasi sosial, karisma, dan komunikasi (CHA >= 25%).',
    primaryStat: StatKey.cha,
    iconCode: 'music',
  );

  static const RpgClass monk = RpgClass(
    id: 'monk',
    name: 'Monk',
    titleIndonesian: 'Pertapa Disiplin',
    description: 'Fokus pada kedisiplinan diri dan konsistensi (DIS >= 25%).',
    primaryStat: StatKey.dis,
    iconCode: 'flame',
  );

  static const RpgClass merchant = RpgClass(
    id: 'merchant',
    name: 'Merchant',
    titleIndonesian: 'Saudagar',
    description: 'Fokus pada manajemen finansial, hemat, dan aset (WLT >= 25%).',
    primaryStat: StatKey.wlt,
    iconCode: 'coins',
  );

  static const RpgClass adventurer = RpgClass(
    id: 'adventurer',
    name: 'Adventurer',
    titleIndonesian: 'Petualang Seimbang',
    description: 'Stat berkembang secara seimbang tanpa kecondongan tunggal.',
    primaryStat: null,
    iconCode: 'compass',
  );

  static const List<RpgClass> allClasses = [
    newbie,
    warrior,
    scholar,
    paladin,
    bard,
    monk,
    merchant,
    adventurer,
  ];

  /// Hitung kelas berdasarkan map total XP per stat.
  ///
  /// PRD 7.7:
  /// - totalXp < 300 -> Newbie
  /// - share = xpStat / totalXp
  /// - Stat share tertinggi dan >= 25% -> Warrior / Scholar / Paladin / Bard / Monk / Merchant
  /// - Jika tidak ada yang >= 25% atau selisih max-min < 15% -> Adventurer
  static RpgClass resolve(Map<StatKey, int> statXpMap) {
    var totalXp = 0;
    for (final xp in statXpMap.values) {
      if (xp > 0) totalXp += xp;
    }

    if (totalXp < 300) {
      return newbie;
    }

    // Cari max share dan min share
    StatKey? highestStat;
    var maxVal = -1;
    var minVal = 999999999;

    for (final stat in StatKey.values) {
      final val = statXpMap[stat] ?? 0;
      if (val > maxVal) {
        maxVal = val;
        highestStat = stat;
      }
      if (val < minVal) {
        minVal = val;
      }
    }

    final maxShare = maxVal / totalXp;
    final minShare = minVal / totalXp;

    if (maxShare >= 0.25 && highestStat != null) {
      return switch (highestStat) {
        StatKey.str => warrior,
        StatKey.intelligence => scholar,
        StatKey.vit => paladin,
        StatKey.cha => bard,
        StatKey.dis => monk,
        StatKey.wlt => merchant,
      };
    }

    // Bila tidak ada yang >= 25% atau selisih max-min < 15%
    if (maxShare < 0.25 || (maxShare - minShare) < 0.15) {
      return adventurer;
    }

    return adventurer;
  }
}
