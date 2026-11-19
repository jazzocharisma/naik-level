import 'package:naik_level/core/utils/date_utils.dart';

/// Batas waktu pencatatan aktivitas (PRD F4-AC6).
abstract final class ActivityWindow {
  /// Aktivitas boleh dicatat mundur maksimal 7 hari (termasuk hari ini).
  static const int maxDaysBack = 7;

  /// True bila [loggedAt] jatuh pada hari ini atau maksimal [maxDaysBack] hari
  /// ke belakang. Tanggal di masa depan selalu ditolak.
  static bool isAllowed({required DateTime loggedAt, required DateTime now}) {
    final today = startOfLocalDay(now);
    final day = startOfLocalDay(loggedAt);
    if (day.isAfter(today)) {
      return false;
    }
    final earliest = DateTime(today.year, today.month, today.day - maxDaysBack);
    return !day.isBefore(earliest);
  }
}
