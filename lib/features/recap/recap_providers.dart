import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/repositories/recap_repository_provider.dart';
import 'package:naik_level/domain/entities/recap_period.dart';

/// Notifier periode recap aktif (weekly/monthly/allTime).
class SelectedPeriodNotifier extends Notifier<PeriodType> {
  @override
  PeriodType build() => PeriodType.weekly;

  void setPeriod(PeriodType period) => state = period;
}

/// Provider untuk periode recap aktif.
final selectedPeriodProvider =
    NotifierProvider<SelectedPeriodNotifier, PeriodType>(
  SelectedPeriodNotifier.new,
);

/// Provider untuk data recap berdasarkan periode terpilih.
final recapDataProvider = FutureProvider<RecapPeriod>((ref) async {
  final periodType = ref.watch(selectedPeriodProvider);
  final repo = ref.watch(recapRepositoryProvider);
  return repo.getRecap(periodType);
});
