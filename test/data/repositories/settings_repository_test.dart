import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/settings_repository.dart';
import 'package:naik_level/domain/entities/app_settings.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('default settings saat tabel kosong', () async {
    final settings = await repo.getSettings();
    expect(settings.themeMode, AppThemeMode.dark);
    expect(settings.soundEnabled, isTrue);
    expect(settings.hapticEnabled, isTrue);
    expect(settings.notificationsEnabled, isTrue);
    expect(settings.reminderTime, '20:00');
  });

  test('update dan persist themeMode', () async {
    await repo.setThemeMode(AppThemeMode.light);
    final settings = await repo.getSettings();
    expect(settings.themeMode, AppThemeMode.light);
  });

  test('update dan persist sound, haptic, notif, dan reminderTime', () async {
    await repo.setSoundEnabled(false);
    await repo.setHapticEnabled(false);
    await repo.setNotificationsEnabled(false);
    await repo.setReminderTime('07:30');

    final settings = await repo.getSettings();
    expect(settings.soundEnabled, isFalse);
    expect(settings.hapticEnabled, isFalse);
    expect(settings.notificationsEnabled, isFalse);
    expect(settings.reminderTime, '07:30');
  });

  test('watchSettings memancarkan update secara reaktif', () async {
    final expectation = expectLater(
      repo.watchSettings(),
      emitsThrough(
        predicate<AppSettings>((s) => s.themeMode == AppThemeMode.light),
      ),
    );

    await repo.setThemeMode(AppThemeMode.light);
    await expectation;
  });
}
