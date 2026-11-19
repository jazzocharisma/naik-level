import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/domain/clock.dart';

/// Waktu global. Di test, override dengan clock tetap agar deterministik.
final clockProvider = Provider<Clock>((ref) => const SystemClock());
