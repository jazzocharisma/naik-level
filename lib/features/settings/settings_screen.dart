import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/backup_repository_provider.dart';
import 'package:naik_level/domain/entities/app_settings.dart';
import 'package:naik_level/features/settings/settings_providers.dart';

/// Layar Pengaturan (PRD F15).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showExportConfirmDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ekspor Backup'),
        content: const Text(
          'Backup mengekspor semua data ke file JSON & share. File dipakai untuk restore di perangkat lain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PixelColors.gold,
              foregroundColor: PixelColors.border,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('EKSPOR'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final repo = ref.read(backupRepositoryProvider);
    final path = await repo.exportAndShare();
    if (path != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup disimpan ke $path'),
          backgroundColor: PixelColors.green,
        ),
      );
    }
  }

  Future<void> _showImportConfirmDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Impor Backup'),
        content: const Text(
          'Impor menimpa semua data saat ini dengan data backup. Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PixelColors.red,
              foregroundColor: PixelColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('IMPOR'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final repo = ref.read(backupRepositoryProvider);
    try {
      await repo.importFromFile();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup berhasil diimpor!'),
            backgroundColor: PixelColors.green,
          ),
        );
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal impor: $e'),
            backgroundColor: PixelColors.red,
          ),
        );
      }
    }
  }

  Future<void> _showDeleteAllDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Semua Data'),
        content: const Text(
          'Tindakan ini menghapus seluruh data secara permanen. Tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PixelColors.red,
              foregroundColor: PixelColors.textPrimary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(backupRepositoryProvider).clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data berhasil dihapus.'),
          backgroundColor: PixelColors.red,
        ),
      );
      context.go(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                PixelButton(
                  label: 'EKSPOR BACKUP',
                  icon: Icons.save,
                  onPressed: () => _showExportConfirmDialog(context, ref),
                ),
                const SizedBox(height: 8),
                PixelButton(
                  label: 'IMPOR BACKUP',
                  icon: Icons.folder_open,
                  onPressed: () => _showImportConfirmDialog(context, ref),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Peringatan: Backup berbasis skema v1. Jangan pakai file backup dari versi lain.',
                  style: TextStyle(
                    fontSize: 10,
                    color: PixelColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SettingsTogglesPanel(),
          const SizedBox(height: 16),
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Akun',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                PixelButton(
                  label: 'HAPUS SEMUA DATA',
                  icon: Icons.delete_forever,
                  color: PixelColors.red,
                  foregroundColor: PixelColors.textPrimary,
                  onPressed: () => _showDeleteAllDialog(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTogglesPanel extends ConsumerWidget {
  const _SettingsTogglesPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final settings = settingsAsync.asData?.value ?? const AppSettings();
    final repo = ref.read(settingsRepositoryProvider);

    return PixelPanel(
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tampilan & Feedback',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: PixelColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Tema Gelap', style: TextStyle(color: PixelColors.textPrimary)),
            value: settings.themeMode == AppThemeMode.dark,
            onChanged: (v) => repo.setThemeMode(v ? AppThemeMode.dark : AppThemeMode.light),
          ),
          SwitchListTile(
            title: const Text('Suara', style: TextStyle(color: PixelColors.textPrimary)),
            value: settings.soundEnabled,
            onChanged: repo.setSoundEnabled,
          ),
          SwitchListTile(
            title: const Text('Haptic', style: TextStyle(color: PixelColors.textPrimary)),
            value: settings.hapticEnabled,
            onChanged: repo.setHapticEnabled,
          ),
          SwitchListTile(
            title: const Text('Notifikasi', style: TextStyle(color: PixelColors.textPrimary)),
            value: settings.notificationsEnabled,
            onChanged: repo.setNotificationsEnabled,
          ),
          Material(
            color: Colors.transparent,
            child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Waktu Pengingat', style: TextStyle(color: PixelColors.textPrimary)),
            subtitle: Text(settings.reminderTime, style: const TextStyle(color: PixelColors.textMuted)),
            trailing: const Icon(Icons.schedule, color: PixelColors.textMuted),
            onTap: () async {
              final now = TimeOfDay.now();
              final picked = await showTimePicker(
                context: context,
                initialTime: now,
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.dark(),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                final hh = picked.hour.toString().padLeft(2, '0');
                final mm = picked.minute.toString().padLeft(2, '0');
                unawaited(repo.setReminderTime('$hh:$mm'));
              }
            },
          ),
          ),
        ],
        ),
      ),
    );
  }
}
