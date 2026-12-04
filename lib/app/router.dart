import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/app/shell_scaffold.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/features/achievements/achievements_screen.dart';
import 'package:naik_level/features/activity/activity_history_screen.dart';
import 'package:naik_level/features/home/home_screen.dart';
import 'package:naik_level/features/home/stat_detail_screen.dart';
import 'package:naik_level/features/money/money_screen.dart';
import 'package:naik_level/features/onboarding/onboarding_screen.dart';
import 'package:naik_level/features/quests/quests_screen.dart';
import 'package:naik_level/features/recap/recap_screen.dart';
import 'package:naik_level/features/settings/profile_screen.dart';
import 'package:naik_level/features/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    // Selama onboarding belum selesai, semua rute dialihkan ke onboarding.
    redirect: (context, state) {
      final onboardingDone = ref.read(onboardingStatusProvider);
      final atOnboarding = state.matchedLocation == AppRoutes.onboarding;

      if (!onboardingDone) {
        return atOnboarding ? null : AppRoutes.onboarding;
      }
      if (atOnboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.activity,
        builder: (context, state) => const ActivityHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.achievements,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: AppRoutes.stat,
        builder: (context, state) {
          final stat = state.extra as StatKey?;
          return StatDetailScreen(stat: stat ?? StatKey.str);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quests,
                builder: (context, state) => const QuestsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.money,
                builder: (context, state) => const MoneyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.recap,
                builder: (context, state) => const RecapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
