import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/router.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/features/settings/settings_providers.dart';

class NaikLevelApp extends ConsumerWidget {
  const NaikLevelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(appSettingsProvider).asData?.value;
    final isDark = settings == null || settings.themeMode.name == 'dark';

    return MaterialApp.router(
      title: 'Naik Level',
      debugShowCheckedModeBanner: false,
      theme: buildPixelTheme(isDark: isDark),
      routerConfig: router,
    );
  }
}
