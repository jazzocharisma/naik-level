import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:naik_level/app/app_routes.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/backup_repository_provider.dart';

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
          const PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tema',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.dark_mode, color: PixelColors.textMuted),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dark (Default)',
                        style: TextStyle(color: PixelColors.textPrimary),
                      ),
                    ),
                    Icon(Icons.check, color: PixelColors.gold),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Tema terang: menyusul (Minggu 7).',
                  style: TextStyle(fontSize: 10, color: PixelColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: PixelColors.textPrimary,
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.notifications_active,
                        color: PixelColors.textMuted),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Aktif (placeholder)',
                        style: TextStyle(color: PixelColors.textPrimary),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Pengingat harian & alarm quest: menyusul (Minggu 7).',
                  style: TextStyle(fontSize: 10, color: PixelColors.textMuted),
                ),
              ],
            ),
          ),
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
