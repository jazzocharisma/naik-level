import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/app.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/services/notification_service.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/character_repository.dart';
import 'package:naik_level/domain/clock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  // await AudioService.playTap();

  // Cek sekali di awal apakah karakter sudah ada, supaya onboarding tidak
  // muncul ulang setelah aplikasi dibuka kembali (PRD F1-AC4).
  final db = AppDatabase.defaults();
  final character = await CharacterRepository(
    db,
    clock: const SystemClock(),
  ).getCharacter();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
        onboardingStatusProvider.overrideWith(
          () => OnboardingStatus(initial: character != null),
        ),
      ],
      child: const NaikLevelApp(),
    ),
  );
}
