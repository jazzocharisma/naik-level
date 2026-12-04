/// Hasil perhitungan XP satu aktivitas (PRD F4-AC2).
class ActivityXpPreview {
  const ActivityXpPreview({
    required this.rawXp,
    required this.cappedXp,
    required this.earnedToday,
  });

  /// XP sebelum daily cap.
  final int rawXp;

  /// XP yang akan benar-benar dikreditkan.
  final int cappedXp;

  /// XP stat terkait yang sudah dikreditkan hari itu (sebelum aktivitas ini).
  final int earnedToday;

  bool get isCapped => cappedXp < rawXp;
  int get lostXp => rawXp - cappedXp;
}
