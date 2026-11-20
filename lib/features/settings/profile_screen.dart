import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/core/widgets/pixel_avatar.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/character_repository_provider.dart';
import 'package:naik_level/domain/entities/character_profile.dart';
import 'package:naik_level/features/onboarding/widgets/character_editor.dart';

/// Profil karakter: lihat dan edit nama/avatar (PRD F1-AC5).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final character = ref.watch(characterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: character.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Gagal memuat profil: $error'),
          ),
        ),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Belum ada karakter.'));
          }
          return _ProfileBody(profile: profile);
        },
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});

  final CharacterProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PixelPanel(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: PixelColors.background,
                  border: Border.all(color: PixelColors.border, width: 4),
                ),
                child: PixelAvatar(avatarId: profile.avatarId, size: 64),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Sejak ${formatDateId(profile.createdAt)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PixelButton(
          label: 'EDIT KARAKTER',
          icon: Icons.edit,
          onPressed: () => unawaited(_openEditor(context, ref)),
        ),
        const SizedBox(height: 12),
        PixelButton(
          label: 'PENCAPAIAN',
          icon: Icons.emoji_events,
          onPressed: () => context.push(AppRoutes.achievements),
        ),
        const SizedBox(height: 8),
        PixelButton(
          label: 'PENGATURAN',
          icon: Icons.settings,
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ],
    );
  }

  Future<void> _openEditor(BuildContext context, WidgetRef ref) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: PixelColors.surface,
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420, maxHeight: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: CharacterEditor(
                title: 'Edit Karakter',
                initialName: profile.name,
                initialAvatarId: profile.avatarId,
                submitLabel: 'SIMPAN',
                onSubmit: (name, avatarId) async {
                  await ref
                      .read(characterRepositoryProvider)
                      .save(name: name, avatarId: avatarId);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
