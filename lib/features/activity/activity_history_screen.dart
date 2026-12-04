import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/theme/activity_icons.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_choice_chip.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/data/repositories/activity_repository_provider.dart';
import 'package:naik_level/domain/entities/activity_category.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/features/activity/activity_providers.dart';
import 'package:naik_level/features/activity/widgets/activity_log_sheet.dart';

/// Daftar log aktivitas dengan filter tanggal/stat, edit, dan hapus log
/// (PRD F4-AC5/AC7).
class ActivityHistoryScreen extends ConsumerStatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  ConsumerState<ActivityHistoryScreen> createState() =>
      _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends ConsumerState<ActivityHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Riverpod 3 melarang perubahan provider saat build/initState, jadi reset
    // filter setelah frame pertama. Selalu mulai dari daftar penuh.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(activityFilterProvider.notifier).reset();
      }
    });
  }

  Future<void> _pickDate(ActivityFilter filter) async {
    final now = ref.read(clockProvider).now();
    final picked = await showDatePicker(
      context: context,
      initialDate: filter.day ?? now,
      firstDate: DateTime(2020),
      lastDate: startOfLocalDay(now),
    );
    if (picked == null || !mounted) {
      return;
    }
    ref.read(activityFilterProvider.notifier).setDay(picked);
  }

  Future<void> _openEdit(ActivityLog log) async {
    final updated = await showEditActivityLogSheet(context, log: log);
    if (updated == null || !mounted) {
      return;
    }

    final xp = updated.xpEarned > 0
        ? '+${updated.xpEarned} XP'
        : '0 XP (daily cap)';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Log diperbarui • $xp')));
  }

  Future<void> _confirmDelete(ActivityLog log) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: PixelColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'HAPUS LOG?',
                style: Theme.of(dialogContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                'XP dari log ini akan dikurangi dan seluruh stat dihitung '
                'ulang.',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PixelButton(
                      key: const Key('activity-delete-cancel'),
                      label: 'BATAL',
                      color: PixelColors.surface,
                      foregroundColor: PixelColors.textPrimary,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PixelButton(
                      key: const Key('activity-delete-confirm'),
                      label: 'HAPUS',
                      color: PixelColors.red,
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await ref.read(activityRepositoryProvider).delete(log.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Log dihapus • XP dihitung ulang')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filter = ref.watch(activityFilterProvider);
    final logs = ref.watch(activityLogsProvider);
    final categories = ref.watch(activityCategoriesProvider);
    final categoryById = {
      for (final category
          in categories.asData?.value ?? const <ActivityCategory>[])
        category.id: category,
    };

    final now = ref.read(clockProvider).now();
    final today = startOfLocalDay(now);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final selectedDay = filter.day == null
        ? null
        : startOfLocalDay(filter.day!);
    final isToday = selectedDay != null && selectedDay == today;
    final isYesterday = selectedDay != null && selectedDay == yesterday;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('TANGGAL', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PixelChoiceChip(
                key: const Key('history-day-all'),
                label: 'Semua hari',
                selected: filter.day == null,
                onTap: () =>
                    ref.read(activityFilterProvider.notifier).setDay(null),
              ),
              PixelChoiceChip(
                key: const Key('history-day-today'),
                label: 'Hari ini',
                selected: isToday,
                onTap: () =>
                    ref.read(activityFilterProvider.notifier).setDay(today),
              ),
              PixelChoiceChip(
                key: const Key('history-day-yesterday'),
                label: 'Kemarin',
                selected: isYesterday,
                onTap: () =>
                    ref.read(activityFilterProvider.notifier).setDay(yesterday),
              ),
              PixelChoiceChip(
                key: const Key('history-day-pick'),
                label: selectedDay == null || isToday || isYesterday
                    ? 'Pilih tanggal'
                    : formatDateId(selectedDay),
                icon: Icons.calendar_today,
                selected: selectedDay != null && !isToday && !isYesterday,
                onTap: () => _pickDate(filter),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('STAT', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PixelChoiceChip(
                key: const Key('history-stat-all'),
                label: 'Semua stat',
                selected: filter.stat == null,
                onTap: () =>
                    ref.read(activityFilterProvider.notifier).setStat(null),
              ),
              for (final stat in StatKey.values)
                PixelChoiceChip(
                  key: Key('history-stat-${stat.code}'),
                  label: stat.code,
                  icon: iconForStat(stat),
                  selected: filter.stat == stat,
                  onTap: () =>
                      ref.read(activityFilterProvider.notifier).setStat(stat),
                ),
            ],
          ),
          const SizedBox(height: 20),
          logs.when(
            loading: () => const Center(child: Text('Memuat log...')),
            error: (error, _) => Text('Gagal memuat log: $error'),
            data: (items) {
              if (items.isEmpty) {
                return const PixelPanel(
                  child: Text('Belum ada aktivitas untuk filter ini.'),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${items.length} LOG', style: textTheme.labelSmall),
                  const SizedBox(height: 8),
                  for (final log in items) ...[
                    _LogTile(
                      log: log,
                      category: categoryById[log.categoryId],
                      onEdit: () => _openEdit(log),
                      onDelete: () => _confirmDelete(log),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({
    required this.log,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final ActivityLog log;
  final ActivityCategory? category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final stat = category?.stat ?? StatKey.str;
    final color = colorForStat(stat);
    final total = log.xpEarned > 0 ? '+${log.xpEarned} XP' : '0 XP';

    return PixelPanel(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: PixelColors.background,
              border: Border.all(color: PixelColors.border, width: 3),
            ),
            child: Icon(
              iconForActivity(category?.icon ?? ''),
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category?.name ?? 'Kategori #${log.categoryId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      total,
                      style: TextStyle(
                        fontFamily: PixelFonts.heading,
                        fontSize: 10,
                        color: log.xpEarned > 0
                            ? PixelColors.gold
                            : PixelColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${log.durationMinutes} mnt • '
                  '${log.difficulty.name.toUpperCase()} • '
                  '${formatDateId(log.loggedAt)} ${formatTimeId(log.loggedAt)}',
                  style: textTheme.bodySmall,
                ),
                if (log.note != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    log.note!,
                    style: textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            key: Key('activity-edit-${log.id}'),
            tooltip: 'Edit log',
            icon: const Icon(Icons.edit_outlined, color: PixelColors.gold),
            onPressed: onEdit,
          ),
          IconButton(
            key: Key('activity-delete-${log.id}'),
            tooltip: 'Hapus log',
            icon: const Icon(Icons.delete_outline, color: PixelColors.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
