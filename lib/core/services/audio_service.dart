import 'package:audioplayers/audioplayers.dart';

/// Service pemuturan suara & efek (PRD F16).
class AudioService {
  AudioService._();

  static final AudioPlayer _player = AudioPlayer();

  /// Memutar suara tap.
  static Future<void> playTap() async {
    await _player.play(AssetSource('audio/tap.wav'));
  }

  /// Memutar suara +XP.
  static Future<void> playXp() async {
    await _player.play(AssetSource('audio/xp.wav'));
  }

  /// Memutar suara level-up.
  static Future<void> playLevelUp() async {
    await _player.play(AssetSource('audio/level_up.wav'));
  }

  /// Memutar suara achievement terbuka.
  static Future<void> playAchievement() async {
    await _player.play(AssetSource('audio/achievement.wav'));
  }

  /// Memutar suara quest selesai.
  static Future<void> playQuest() async {
    await _player.play(AssetSource('audio/quest.wav'));
  }

  /// Menghentikan semua pemuturan.
  static Future<void> stop() async {
    await _player.stop();
  }
}
