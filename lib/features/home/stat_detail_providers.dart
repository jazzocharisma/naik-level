import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/repositories/activity_repository_provider.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/stat_day_point.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

/// Riwayat XP per hari (tanggal lokal) untuk satu stat (PRD F3-AC2).
final statHistoryProvider = StreamProvider.family<List<StatDayPoint>, StatKey>((
  ref,
  stat,
) async* {
  yield await ref.watch(xpRepositoryProvider).xpHistory(stat);
});

/// Aktivitas terbaru di satu stat, paling dulu lebih dulu (PRD F3-AC2).
final statActivityLogsProvider =
    StreamProvider.family<List<ActivityLog>, StatKey>((ref, stat) async* {
      yield* ref.watch(activityRepositoryProvider).watchLogs(stat: stat);
    });
