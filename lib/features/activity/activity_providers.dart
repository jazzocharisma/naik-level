import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/repositories/activity_repository_provider.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/stat_key.dart';

/// Filter daftar log aktivitas (PRD F4-AC7). Null berarti tanpa filter.
typedef ActivityFilter = ({DateTime? day, StatKey? stat});

class ActivityFilterNotifier extends Notifier<ActivityFilter> {
  @override
  ActivityFilter build() => (day: null, stat: null);

  void setDay(DateTime? day) => state = (day: day, stat: state.stat);

  void setStat(StatKey? stat) => state = (day: state.day, stat: stat);

  void reset() => state = (day: null, stat: null);
}

final activityFilterProvider =
    NotifierProvider<ActivityFilterNotifier, ActivityFilter>(
      ActivityFilterNotifier.new,
    );

final activityLogsProvider = StreamProvider<List<ActivityLog>>((ref) {
  final filter = ref.watch(activityFilterProvider);
  return ref
      .watch(activityRepositoryProvider)
      .watchLogs(day: filter.day, stat: filter.stat);
});
