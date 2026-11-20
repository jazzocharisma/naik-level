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
final List<QuestTemplate> defaultQuestTemplates = [
  // --- Daily -----------------------------------------------------------------
  const QuestTemplate(
    id: 't1',
    title: 'Jalan tanpa rencana',
    questType: QuestType.daily,
    stat: StatKey.vit,
    rewardXp: 45,
    description: 'Garansi gerak — setiap hari ada aktivitas fisik kecil.',
  ),
  const QuestTemplate(
    id: 't2',
    title: 'Latihan sedikit',
    questType: QuestType.daily,
    stat: StatKey.str,
    rewardXp: 60,
  ),
  const QuestTemplate(
    id: 't3',
    title: 'Fokus di lapangan',
    questType: QuestType.daily,
    stat: StatKey.intelligence,
    rewardXp: 30,
  ),
  const QuestTemplate(
    id: 't4',
    title: 'Discipline momen',
    questType: QuestType.daily,
    stat: StatKey.vit,
    rewardXp: 30,
  ),
  const QuestTemplate(
    id: 't5',
    title: 'Kursus hari ini',
    questType: QuestType.daily,
    stat: StatKey.intelligence,
    rewardXp: 45,
  ),
  const QuestTemplate(
    id: 't6',
    title: 'Networking 5 bsn',
    questType: QuestType.daily,
    stat: StatKey.cha,
    rewardXp: 50,
  ),
  const QuestTemplate(
    id: 't7',
    title: 'Rating bintang 5',
    questType: QuestType.daily,
    stat: StatKey.cha,
    rewardXp: 40,
  ),
  const QuestTemplate(
    id: 't8',
    title: 'Berpikir keras',
    questType: QuestType.daily,
    stat: StatKey.intelligence,
    rewardXp: 50,
  ),
  const QuestTemplate(
    id: 't9',
    title: 'Refleksi kemarin',
    questType: QuestType.daily,
    stat: StatKey.wlt,
    rewardXp: 10,
  ),
  const QuestTemplate(
    id: 't10',
    title: 'Ingat hal besar',
    questType: QuestType.daily,
    stat: StatKey.dis,
    rewardXp: 25,
  ),
  // --- Weekly ----------------------------------------------------------------
  const QuestTemplate(
    id: 't11',
    title: 'Konsisten gym',
    questType: QuestType.weekly,
    stat: StatKey.vit,
    rewardXp: 200,
    deadlineDaysFromNow: 7,
  ),
  const QuestTemplate(
    id: 't12',
    title: 'Seratus kilo',
    questType: QuestType.weekly,
    stat: StatKey.str,
    rewardXp: 150,
    deadlineDaysFromNow: 7,
  ),
  const QuestTemplate(
    id: 't13',
    title: 'Organisasi pekerjaan',
    questType: QuestType.weekly,
    stat: StatKey.dis,
    rewardXp: 80,
    deadlineDaysFromNow: 7,
  ),
  // --- Main ------------------------------------------------------------------
  const QuestTemplate(
    id: 'm1',
    title: 'Pindah ke daerah baru',
    questType: QuestType.main,
    stat: StatKey.dis,
    rewardXp: 400,
    steps: [
      QuestStep(
        index: 0,
        title: 'Simpan paket ke rumah anak kandung',
        done: false,
      ),
      QuestStep(
        index: 1,
        title: 'Tandai rumah baru lewat Google Maps',
        done: false,
      ),
      QuestStep(index: 2, title: 'Lebih suka tempat asal', done: false),
    ],
  ),
  const QuestTemplate(
    id: 'm2',
    title: 'Combo penyimpan',
    questType: QuestType.main,
    stat: StatKey.wlt,
    rewardXp: 500,
    steps: [
      QuestStep(index: 0, title: 'Setor sisa gaji ke tabungan', done: false),
      QuestStep(
        index: 1,
        title: 'Tingkatkan tabungan minimal 2x lipat',
        done: false,
      ),
      QuestStep(index: 2, title: 'Hentikan akun makan jakan', done: false),
    ],
  ),
  const QuestTemplate(
    id: 'm3',
    title: 'Pereka',
    questType: QuestType.main,
    stat: StatKey.intelligence,
    rewardXp: 350,
    steps: [
      QuestStep(index: 0, title: 'Pilih kelas public sehat', done: false),
      QuestStep(
        index: 1,
        title: 'Lakukan minimal tutorial pekerjaan',
        done: false,
      ),
      QuestStep(index: 2, title: 'Temui satu orang pikat baru', done: false),
      QuestStep(index: 3, title: 'Judul paper jumlah 5 kata', done: false),
    ],
  ),
];
