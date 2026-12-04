/// Sumber waktu yang bisa di-inject (PRD bagian 9, prinsip 3).
///
/// Streak, daily cap, dan reset harian bergantung pada "hari ini". Dengan
/// `Clock`, seluruh perilaku itu bisa dites deterministik tanpa menunggu
/// tengah malam.
abstract interface class Clock {
  DateTime now();
}

/// Implementasi produksi: waktu perangkat.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
