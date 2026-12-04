import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/core/widgets/pixel_progress_bar.dart';
import 'package:naik_level/core/widgets/pixel_text_field.dart';
import 'package:naik_level/features/home/weekly_challenge_providers.dart';

class WeeklyChallengeCard extends ConsumerWidget {
  const WeeklyChallengeCard({super.key});

  Future<void> _targetDialog(BuildContext context, WidgetRef ref, {int? current}) async {
    final controller = TextEditingController(text: current?.toString() ?? '500');
    final target = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(current == null ? 'TARGET MINGGUAN' : 'UBAH TARGET'),
        content: PixelTextField(
          controller: controller,
          label: 'XP target',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('BATAL')),
          TextButton(
            onPressed: () => Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('SIMPAN'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (target == null || target <= 0 || !context.mounted) return;
    final actions = ref.read(weeklyChallengeActionsProvider);
    if (current == null) {
      await actions.setTarget(target);
    } else {
      await actions.updateTarget(target);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(weeklyChallengeViewProvider);
    final challenge = view.value?.challenge;
    if (challenge == null) {
      return PixelButton(
        label: 'MULAI WEEKLY CHALLENGE',
        icon: Icons.flag,
        onPressed: () => _targetDialog(context, ref),
      );
    }
    final available = challenge.isGoalReached && !challenge.isClaimed;
    return PixelPanel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.flag, color: PixelColors.gold),
          const SizedBox(width: 8),
          const Expanded(child: Text('WEEKLY CHALLENGE')),
          IconButton(
            tooltip: 'Ubah target',
            onPressed: () => _targetDialog(context, ref, current: challenge.targetXp),
            icon: const Icon(Icons.edit),
          ),
        ]),
        Text('${challenge.currentXp} / ${challenge.targetXp} XP'),
        const SizedBox(height: 8),
        PixelProgressBar(
          value: challenge.progressFraction,
          color: PixelColors.gold,
          semanticLabel: 'Progress weekly challenge',
        ),
        const SizedBox(height: 8),
        Text('${view.value?.daysLeft ?? 0} hari tersisa${view.value?.isOnTrack == true ? ' • ON TRACK' : ''}'),
        if (available) ...[
          const SizedBox(height: 12),
          PixelButton(
            label: 'KLAIM BONUS',
            icon: Icons.stars,
            onPressed: () async {
              final bonus = await ref.read(weeklyChallengeActionsProvider).claimBonus();
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('+$bonus XP DIS')));
            },
          ),
        ],
      ]),
    );
  }
}
