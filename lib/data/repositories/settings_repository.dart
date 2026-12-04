import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/domain/entities/app_settings.dart';

/// Repository untuk membaca dan menyimpan pengaturan aplikasi di tabel settings (PRD F15).
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const _keyThemeMode = 'theme_mode';
  static const _keySoundEnabled = 'sound_enabled';
  static const _keyHapticEnabled = 'haptic_enabled';
  static const _keyNotificationsEnabled = 'notifications_enabled';
  static const _keyReminderTime = 'reminder_time';

  /// Stream reaktif seluruh pengaturan aplikasi.
  Stream<AppSettings> watchSettings() {
    return _db.select(_db.settings).watch().map(_parseSettings);
  }

  /// Ambil pengaturan aplikasi saat ini.
  Future<AppSettings> getSettings() async {
    final rows = await _db.select(_db.settings).get();
    return _parseSettings(rows);
  }

  AppSettings _parseSettings(List<Setting> rows) {
    final map = {for (final r in rows) r.key: r.value};

    final themeStr = map[_keyThemeMode] ?? 'dark';
    final soundStr = map[_keySoundEnabled] ?? 'true';
    final hapticStr = map[_keyHapticEnabled] ?? 'true';
    final notifStr = map[_keyNotificationsEnabled] ?? 'true';
    final reminderStr = map[_keyReminderTime] ?? '20:00';

    return AppSettings(
      themeMode: AppThemeMode.fromString(themeStr),
      soundEnabled: soundStr == 'true',
      hapticEnabled: hapticStr == 'true',
      notificationsEnabled: notifStr == 'true',
      reminderTime: reminderStr,
    );
  }

  Future<void> _setSetting(String key, String value) async {
    await _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(key: key, value: value),
        );
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    await _setSetting(_keyThemeMode, mode.name);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    await _setSetting(_keySoundEnabled, enabled.toString());
  }

  Future<void> setHapticEnabled(bool enabled) async {
    await _setSetting(_keyHapticEnabled, enabled.toString());
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _setSetting(_keyNotificationsEnabled, enabled.toString());
  }

  Future<void> setReminderTime(String time) async {
    await _setSetting(_keyReminderTime, time);
  }
}
