/// Mode tema aplikasi (PRD F15).
enum AppThemeMode {
  dark,
  light;

  static AppThemeMode fromString(String value) {
    return value.toLowerCase() == 'light' ? AppThemeMode.light : AppThemeMode.dark;
  }
}

/// Model pengaturan aplikasi (PRD F13, F15, F16).
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.dark,
    this.soundEnabled = true,
    this.hapticEnabled = true,
    this.notificationsEnabled = true,
    this.reminderTime = '20:00',
  });

  final AppThemeMode themeMode;
  final bool soundEnabled;
  final bool hapticEnabled;
  final bool notificationsEnabled;
  final String reminderTime;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    bool? soundEnabled,
    bool? hapticEnabled,
    bool? notificationsEnabled,
    String? reminderTime,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.soundEnabled == soundEnabled &&
        other.hapticEnabled == hapticEnabled &&
        other.notificationsEnabled == notificationsEnabled &&
        other.reminderTime == reminderTime;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        soundEnabled,
        hapticEnabled,
        notificationsEnabled,
        reminderTime,
      );
}
