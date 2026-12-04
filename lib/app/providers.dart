import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/domain/clock.dart';

/// Waktu global. Di test, override dengan clock tetap agar deterministik.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Status onboarding. Nilai awal diisi dari database saat bootstrap di
/// `main.dart`; setelah karakter dibuat, `complete()` membuka rute utama.
class OnboardingStatus extends Notifier<bool> {
  OnboardingStatus({this.initial = false});

  final bool initial;

  @override
  bool build() => initial;

  void complete() => state = true;
}

final onboardingStatusProvider = NotifierProvider<OnboardingStatus, bool>(
  OnboardingStatus.new,
);
