import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/character_repository_provider.dart';
import 'package:naik_level/features/onboarding/widgets/character_editor.dart';

/// Alur onboarding: 3 halaman tutorial yang bisa dilewati, lalu pembuatan
/// karakter (PRD F1). Karakter langsung disimpan lokal sebelum masuk Home.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _creationPage = 3;

  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _createCharacter(String name, int avatarId) async {
    await ref
        .read(characterRepositoryProvider)
        .save(name: name, avatarId: avatarId);
    ref.read(onboardingStatusProvider.notifier).complete();

    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'NAIK LEVEL',
                      style: textTheme.titleLarge?.copyWith(
                        color: PixelColors.gold,
                      ),
                    ),
                  ),
                  if (_page < _creationPage)
                    TextButton(
                      onPressed: () => _goToPage(_creationPage),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: PixelColors.textMuted,
                      ),
                      child: const Text(
                        'LEWATI',
                        style: TextStyle(
                          fontFamily: PixelFonts.heading,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  const _TutorialPage(
                    icon: Icons.auto_awesome,
                    title: 'Selamat datang, Hero!',
                    body:
                        'Hidupmu adalah game. Setiap aktivitas produktif '
                        'memberi XP dan menaikkan level karaktermu.',
                  ),
                  const _TutorialPage(
                    icon: Icons.trending_up,
                    title: 'Catat Aktivitas',
                    body:
                        'Olahraga, belajar, tidur cukup, networking, dan '
                        'menabung semuanya tercatat sebagai progres.',
                  ),
                  const _TutorialPage(
                    icon: Icons.shield,
                    title: 'Naikkan 6 Stat',
                    body:
                        'STR, INT, VIT, CHA, DIS, dan WLT tumbuh dari '
                        'kebiasaanmu. Buka achievement dan jadilah Legenda.',
                  ),
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: PixelPanel(
                      child: CharacterEditor(
                        initialName: '',
                        initialAvatarId: 1,
                        submitLabel: 'MULAI PETUALANGAN',
                        onSubmit: _createCharacter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _PageDots(count: 4, active: _page),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _TutorialPage extends StatelessWidget {
  const _TutorialPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: PixelPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PixelColors.background,
                  border: Border.all(color: PixelColors.border, width: 4),
                ),
                child: Icon(icon, size: 56, color: PixelColors.gold),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Text('Geser untuk lanjut  →', style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: i == active ? PixelColors.gold : PixelColors.surface,
              border: Border.all(color: PixelColors.border, width: 2),
            ),
          ),
      ],
    );
  }
}
