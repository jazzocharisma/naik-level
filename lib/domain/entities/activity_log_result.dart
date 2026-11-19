import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/stat_progress.dart';

/// Hasil pencatatan aktivitas: log yang tersimpan plus kondisi stat sebelum
/// dan sesudah XP dikreditkan (dipakai untuk animasi +XP & level-up, PRD
/// F4-AC3).
class ActivityLogResult {
  const ActivityLogResult({
    required this.log,
    required this.before,
    required this.after,
  });

  final ActivityLog log;
  final StatProgress before;
  final StatProgress after;

  int get xpEarned => log.xpEarned;

  bool get leveledUp => after.level > before.level;
}
