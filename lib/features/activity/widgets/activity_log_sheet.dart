import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/core/theme/activity_icons.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';
import 'package:naik_level/core/theme/stat_visuals.dart';
import 'package:naik_level/core/utils/date_utils.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_choice_chip.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/core/widgets/pixel_text_field.dart';
import 'package:naik_level/data/repositories/activity_repository.dart';
import 'package:naik_level/data/repositories/activity_repository_provider.dart';
import 'package:naik_level/domain/activity_window.dart';
import 'package:naik_level/domain/entities/activity_category.dart';
import 'package:naik_level/domain/entities/activity_log.dart';
import 'package:naik_level/domain/entities/activity_log_result.dart';
import 'package:naik_level/domain/entities/activity_xp_preview.dart';
import 'package:naik_level/domain/entities/difficulty.dart';
import 'package:naik_level/features/achievements/achievement_providers.dart';

/// Membuka form catat aktivitas. Mengembalikan hasil yang tersimpan, atau null
/// bila pengguna menutup sheet.
Future<ActivityLogResult?> showActivityLogSheet(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showModalBottomSheet<ActivityLogResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ActivityLogSheet(initialDate: initialDate),
  );
}

/// Membuka form edit log yang sudah ada (PRD F4-AC5).
Future<ActivityLog?> showEditActivityLogSheet(
  BuildContext context, {
  required ActivityLog log,
}) {
  return showModalBottomSheet<ActivityLog>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ActivityLogSheet(initialLog: log),
  );
}

/// Form cepat catat/edit aktivitas (PRD F4-AC1/AC2/AC5/AC6).
class ActivityLogSheet extends ConsumerStatefulWidget {
  const ActivityLogSheet({this.initialDate, this.initialLog, super.key})
    : assert(
        initialDate == null || initialLog == null,
        'isi salah satu: initialDate atau initialLog',
      );

  final DateTime? initialDate;

  /// Bila diisi, sheet berjalan dalam mode edit.
  final ActivityLog? initialLog;

  bool get isEditing => initialLog != null;

  @override
  ConsumerState<ActivityLogSheet> createState() => _ActivityLogSheetState();
}

class _ActivityLogSheetState extends ConsumerState<ActivityLogSheet> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController(text: '30');
  final _noteController = TextEditingController();

  List<ActivityCategory> _categories = const [];
  int? _categoryId;
  Difficulty _difficulty = Difficulty.normal;
  late DateTime _loggedAt;
  ActivityXpPreview? _preview;
  bool _saving = false;
  String? _error;

  /// Mencegah hasil preview lama menimpa hasil yang lebih baru.
  int _previewToken = 0;

  @override
  void initState() {
    super.initState();
    final log = widget.initialLog;
    _loggedAt =
        log?.loggedAt.toLocal() ??
        widget.initialDate ??
        ref.read(clockProvider).now();
    if (log != null) {
      _categoryId = log.categoryId;
      _difficulty = log.difficulty;
      _durationController.text = '${log.durationMinutes}';
      _noteController.text = log.note ?? '';
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _durationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final categories = await ref
        .read(activityRepositoryProvider)
        .getCategories();
    if (!mounted) {
      return;
    }
    setState(() {
      _categories = categories;
      final current = _categoryId;
      final hasCurrent = categories.any((c) => c.id == current);
      if (!hasCurrent) {
        _categoryId = categories.isEmpty ? null : categories.first.id;
      }
    });
    await _refreshPreview();
  }

  Future<void> _refreshPreview() async {
    final categoryId = _categoryId;
    final minutes = int.tryParse(_durationController.text.trim());
    if (categoryId == null ||
        minutes == null ||
        minutes <= 0 ||
        minutes > ActivityRepository.maxDurationMinutes) {
      if (mounted) {
        setState(() => _preview = null);
      }
      return;
    }

    final token = ++_previewToken;
    final preview = await ref
        .read(activityRepositoryProvider)
        .preview(
          categoryId: categoryId,
          durationMinutes: minutes,
          difficulty: _difficulty,
          loggedAt: _loggedAt,
          excludeLogId: widget.initialLog?.id,
        );
    if (!mounted || token != _previewToken) {
      return;
    }
    setState(() => _preview = preview);
  }

  /// Tanggal paling awal yang boleh dipilih. Log lama yang sedang diedit tetap
  /// boleh mempertahankan tanggalnya walau sudah lewat jendela backdate.
  DateTime get _earliestDate {
    final now = ref.read(clockProvider).now();
    final today = startOfLocalDay(now);
    final cutoff = DateTime(
      today.year,
      today.month,
      today.day - ActivityWindow.maxDaysBack,
    );
    final existing = widget.initialLog;
    if (existing == null) {
      return cutoff;
    }
    final existingDay = startOfLocalDay(existing.loggedAt.toLocal());
    return existingDay.isBefore(cutoff) ? existingDay : cutoff;
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider).now();
    final today = startOfLocalDay(now);
    final earliest = _earliestDate;
    final initial = _loggedAt.isBefore(earliest) ? earliest : _loggedAt;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: earliest,
      lastDate: today,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _loggedAt = picked);
    await _refreshPreview();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _categoryId == null) {
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final repository = ref.read(activityRepositoryProvider);
    final durationMinutes = int.parse(_durationController.text.trim());

    try {
      if (widget.initialLog case final log?) {
        final updated = await repository.update(
          id: log.id,
          categoryId: _categoryId!,
          durationMinutes: durationMinutes,
          difficulty: _difficulty,
          note: _noteController.text,
          loggedAt: _loggedAt,
        );
        if (mounted) {
          Navigator.of(context).pop(updated);
        }
      } else {
        final result = await repository.create(
          categoryId: _categoryId!,
          durationMinutes: durationMinutes,
          difficulty: _difficulty,
          note: _noteController.text,
          loggedAt: _loggedAt,
        );
        if (mounted) {
          // Evaluasi achievement setelah aktivitas berhasil dicatat
          await ref
              .read(achievementNotifierProvider.notifier)
              .evaluateAndUnlock(context: context);
          
          if (mounted) {
            Navigator.of(context).pop(result);
          }
        }
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Gagal menyimpan: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final now = ref.read(clockProvider).now();
    final selectedDate = startOfLocalDay(_loggedAt);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        decoration: const BoxDecoration(
          color: PixelColors.surface,
          border: Border(top: BorderSide(color: PixelColors.border, width: 4)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 6,
                      color: PixelColors.border,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.isEditing ? 'EDIT AKTIVITAS' : 'CATAT AKTIVITAS',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _CategoryDropdown(
                    categories: _categories,
                    value: _categoryId,
                    onChanged: (id) {
                      setState(() => _categoryId = id);
                      _refreshPreview();
                    },
                  ),
                  const SizedBox(height: 16),
                  PixelTextField(
                    key: const Key('activity-duration'),
                    controller: _durationController,
                    label: 'Durasi (menit)',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      final minutes = int.tryParse(value?.trim() ?? '');
                      if (minutes == null || minutes <= 0) {
                        return 'Isi durasi 1-1440 menit';
                      }
                      if (minutes > ActivityRepository.maxDurationMinutes) {
                        return 'Maksimal 1440 menit (24 jam)';
                      }
                      return null;
                    },
                    onChanged: (_) => _refreshPreview(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'KESULITAN',
                    style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final difficulty in Difficulty.values) ...[
                        Expanded(
                          child: _DifficultyButton(
                            difficulty: difficulty,
                            selected: _difficulty == difficulty,
                            onTap: () {
                              setState(() => _difficulty = difficulty);
                              _refreshPreview();
                            },
                          ),
                        ),
                        if (difficulty != Difficulty.values.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'TANGGAL',
                    style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PixelChoiceChip(
                        key: const Key('date-today'),
                        label: 'Hari ini',
                        selected: _isSameDay(selectedDate, now),
                        onTap: () {
                          setState(() => _loggedAt = now);
                          _refreshPreview();
                        },
                      ),
                      PixelChoiceChip(
                        key: const Key('date-yesterday'),
                        label: 'Kemarin',
                        selected: _isSameDay(
                          selectedDate,
                          now.subtract(const Duration(days: 1)),
                        ),
                        onTap: () {
                          setState(
                            () => _loggedAt = now.subtract(
                              const Duration(days: 1),
                            ),
                          );
                          _refreshPreview();
                        },
                      ),
                      PixelChoiceChip(
                        key: const Key('date-pick'),
                        label: _isTodayOrYesterday(selectedDate, now)
                            ? 'Pilih tanggal'
                            : formatDateId(selectedDate),
                        icon: Icons.calendar_today,
                        selected: !_isTodayOrYesterday(selectedDate, now),
                        onTap: _pickDate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PixelTextField(
                    key: const Key('activity-note'),
                    controller: _noteController,
                    label: 'Catatan (opsional)',
                    hintText: 'mis. sesi pagi',
                    maxLength: ActivityRepository.maxNoteLength,
                  ),
                  const SizedBox(height: 8),
                  _PreviewPanel(preview: _preview),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: textTheme.bodySmall?.copyWith(
                        color: PixelColors.red,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  PixelButton(
                    key: const Key('activity-save'),
                    label: _saving
                        ? 'MENYIMPAN...'
                        : widget.isEditing
                        ? 'SIMPAN PERUBAHAN'
                        : 'SIMPAN LOG',
                    icon: Icons.check,
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) => localDateKey(a) == localDateKey(b);

  bool _isTodayOrYesterday(DateTime day, DateTime now) =>
      _isSameDay(day, now) ||
      _isSameDay(day, now.subtract(const Duration(days: 1)));
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<ActivityCategory> categories;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      key: const Key('activity-category'),
      initialValue: value,
      isExpanded: true,
      dropdownColor: PixelColors.surface,
      icon: const Icon(Icons.arrow_drop_down, color: PixelColors.gold),
      style: const TextStyle(
        fontFamily: PixelFonts.body,
        fontSize: 18,
        color: PixelColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: 'Kategori',
        labelStyle: const TextStyle(
          fontFamily: PixelFonts.body,
          fontSize: 16,
          color: PixelColors.textMuted,
        ),
        filled: true,
        fillColor: PixelColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: _border(PixelColors.border),
        focusedBorder: _border(PixelColors.gold),
      ),
      items: [
        for (final category in categories)
          DropdownMenuItem<int>(
            value: category.id,
            child: Row(
              children: [
                Icon(
                  iconForActivity(category.icon),
                  size: 18,
                  color: colorForStat(category.stat),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  category.stat.code,
                  style: TextStyle(
                    fontFamily: PixelFonts.heading,
                    fontSize: 8,
                    color: colorForStat(category.stat),
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }

  InputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: color, width: 4),
    );
  }
}

class _DifficultyButton extends StatelessWidget {
  const _DifficultyButton({
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  static const _labels = {
    Difficulty.easy: 'EASY',
    Difficulty.normal: 'NORMAL',
    Difficulty.hard: 'HARD',
  };

  static const _multipliers = {
    Difficulty.easy: 'x0.8',
    Difficulty.normal: 'x1.0',
    Difficulty.hard: 'x1.3',
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Kesulitan ${_labels[difficulty]}',
      child: InkWell(
        key: Key('difficulty-${difficulty.code}'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? PixelColors.gold : PixelColors.background,
            border: Border.all(color: PixelColors.border, width: 4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _labels[difficulty]!,
                style: TextStyle(
                  fontFamily: PixelFonts.heading,
                  fontSize: 9,
                  color: selected
                      ? PixelColors.background
                      : PixelColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _multipliers[difficulty]!,
                style: TextStyle(
                  fontFamily: PixelFonts.body,
                  fontSize: 13,
                  color: selected
                      ? PixelColors.background
                      : PixelColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({required this.preview});

  final ActivityXpPreview? preview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final current = preview;
    final maxDailyCap = GameConfig.dailyCapTiers.last.upToXp;

    String subtitle;
    if (current == null) {
      subtitle = 'Isi durasi untuk melihat XP';
    } else if (current.isCapped) {
      subtitle =
          'Daily cap: ${current.rawXp} XP → ${current.cappedXp} XP '
          '(sudah ${current.earnedToday}/$maxDailyCap XP hari ini)';
    } else {
      subtitle = '${current.earnedToday}/$maxDailyCap XP didapat hari ini';
    }

    return PixelPanel(
      color: PixelColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'PRATINJAU XP',
                style: textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Text(
                current == null ? '...' : '+${current.cappedXp} XP',
                style: const TextStyle(
                  fontFamily: PixelFonts.heading,
                  fontSize: 16,
                  color: PixelColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
