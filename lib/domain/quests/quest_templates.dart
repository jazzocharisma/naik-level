import 'package:naik_level/domain/entities/quest.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

/// Satu template quest bawaan (PRD F6-AC2: min. 15 template).
class QuestTemplate {
  const QuestTemplate({
    required this.id,
    required this.title,
    required this.questType,
    required this.stat,
    required this.rewardXp,
    this.steps = const [],
    this.deadlineDaysFromNow,
    this.description,
  });

  final String id;
  final String title;
  final QuestType questType;
  final StatKey stat;
  final int rewardXp;

  /// Untuk substeps Main Quest (PRD F6-AC4).
  final List<QuestStep> steps;

  /// Hingga hari setelah `now` untuk deadline quest, bila berlaku (opsional).
  final int? deadlineDaysFromNow;

  final String? description;
}

/// Daftar template default — jamin minimal 15 (PRD F6-AC2).
///
/// Rentang XP mengikuti PRD 7.5: Daily 20-50, Weekly 80-200, Main 300-1.000.
const List<QuestTemplate> defaultQuestTemplates = [
  // --- Daily -----------------------------------------------------------------
  QuestTemplate(
    id: 'd1',
    title: 'Jalan kaki 20 menit',
    questType: QuestType.daily,
    stat: StatKey.vit,
    rewardXp: 30,
    description: 'Gerak ringan setiap hari, di mana pun.',
  ),
  QuestTemplate(
    id: 'd2',
    title: 'Latihan beban 30 menit',
    questType: QuestType.daily,
    stat: StatKey.str,
    rewardXp: 50,
  ),
  QuestTemplate(
    id: 'd3',
    title: 'Baca 20 halaman',
    questType: QuestType.daily,
    stat: StatKey.intelligence,
    rewardXp: 40,
  ),
  QuestTemplate(
    id: 'd4',
    title: 'Minum air 8 gelas',
    questType: QuestType.daily,
    stat: StatKey.vit,
    rewardXp: 25,
  ),
  QuestTemplate(
    id: 'd5',
    title: 'Tidur minimal 7 jam',
    questType: QuestType.daily,
    stat: StatKey.vit,
    rewardXp: 30,
  ),
  QuestTemplate(
    id: 'd6',
    title: 'Tulis jurnal singkat',
    questType: QuestType.daily,
    stat: StatKey.intelligence,
    rewardXp: 25,
  ),
  QuestTemplate(
    id: 'd7',
    title: 'Hubungi satu teman',
    questType: QuestType.daily,
    stat: StatKey.cha,
    rewardXp: 35,
  ),
  QuestTemplate(
    id: 'd8',
    title: 'Catat pengeluaran hari ini',
    questType: QuestType.daily,
    stat: StatKey.wlt,
    rewardXp: 20,
  ),
  QuestTemplate(
    id: 'd9',
    title: 'Sesi fokus 25 menit',
    questType: QuestType.daily,
    stat: StatKey.intelligence,
    rewardXp: 35,
  ),
  QuestTemplate(
    id: 'd10',
    title: 'Peregangan 10 menit',
    questType: QuestType.daily,
    stat: StatKey.vit,
    rewardXp: 20,
  ),
  // --- Weekly ----------------------------------------------------------------
  QuestTemplate(
    id: 'w1',
    title: 'Olahraga 3x minggu ini',
    questType: QuestType.weekly,
    stat: StatKey.str,
    rewardXp: 150,
    deadlineDaysFromNow: 7,
  ),
  QuestTemplate(
    id: 'w2',
    title: 'Selesaikan satu buku',
    questType: QuestType.weekly,
    stat: StatKey.intelligence,
    rewardXp: 180,
    deadlineDaysFromNow: 7,
  ),
  QuestTemplate(
    id: 'w3',
    title: 'Sisihkan tabungan mingguan',
    questType: QuestType.weekly,
    stat: StatKey.wlt,
    rewardXp: 100,
    deadlineDaysFromNow: 7,
  ),
  QuestTemplate(
    id: 'w4',
    title: 'Kenalan dengan 3 orang baru',
    questType: QuestType.weekly,
    stat: StatKey.cha,
    rewardXp: 120,
    deadlineDaysFromNow: 7,
  ),
  // --- Main ------------------------------------------------------------------
  QuestTemplate(
    id: 'm1',
    title: 'Turun 5 kg',
    questType: QuestType.main,
    stat: StatKey.vit,
    rewardXp: 600,
    deadlineDaysFromNow: 90,
    steps: [
      QuestStep(
        index: 0,
        title: 'Ukur berat awal dan tentukan target',
        done: false,
      ),
      QuestStep(
        index: 1,
        title: 'Olahraga 3x per minggu selama 8 minggu',
        done: false,
      ),
      QuestStep(
        index: 2,
        title: 'Jaga pola makan selama 8 minggu',
        done: false,
      ),
      QuestStep(index: 3, title: 'Timbang dan evaluasi hasil', done: false),
    ],
  ),
  QuestTemplate(
    id: 'm2',
    title: 'Dana darurat 6 bulan',
    questType: QuestType.main,
    stat: StatKey.wlt,
    rewardXp: 800,
    deadlineDaysFromNow: 365,
    steps: [
      QuestStep(
        index: 0,
        title: 'Hitung pengeluaran bulanan rata-rata',
        done: false,
      ),
      QuestStep(
        index: 1,
        title: 'Tentukan target 6 bulan pengeluaran',
        done: false,
      ),
      QuestStep(
        index: 2,
        title: 'Sisihkan 20% penghasilan tiap bulan',
        done: false,
      ),
      QuestStep(index: 3, title: 'Capai target dan tinjau ulang', done: false),
    ],
  ),
  QuestTemplate(
    id: 'm3',
    title: 'Sertifikasi keahlian',
    questType: QuestType.main,
    stat: StatKey.intelligence,
    rewardXp: 700,
    deadlineDaysFromNow: 180,
    steps: [
      QuestStep(index: 0, title: 'Pilih sertifikasi yang relevan', done: false),
      QuestStep(index: 1, title: 'Susun jadwal belajar', done: false),
      QuestStep(index: 2, title: 'Selesaikan materi dan latihan', done: false),
      QuestStep(index: 3, title: 'Ikuti ujian sertifikasi', done: false),
    ],
  ),
];
