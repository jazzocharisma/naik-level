import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/settings_repository.dart';
import 'package:naik_level/domain/entities/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SettingsRepository(db);
});

final appSettingsProvider = StreamProvider<AppSettings>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchSettings();
});
