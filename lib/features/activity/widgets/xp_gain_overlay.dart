import 'dart:async';

import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';

/// Animasi angka `+XP` yang melayang lalu memudar (PRD F4-AC3).
///
/// Future selesai saat animasi berakhir, sehingga pemanggil bisa menampilkan
/// dialog level-up setelahnya.
abstract final class XpGainOverlay {
  static Future<void> show(
    BuildContext context, {
    required int amount,
    required String statCode,
    required Color color,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    final completer = Completer<void>();
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: IgnorePointer(
          child: _FloatingXp(
            amount: amount,
            statCode: statCode,
            color: color,
            onCompleted: () {
              if (entry.mounted) {
                entry.remove();
              }
              if (!completer.isCompleted) {
                completer.complete();
              }
            },
          ),
        ),
      ),
    );

    overlay.insert(entry);
    return completer.future;
  }
}

class _FloatingXp extends StatefulWidget {
  const _FloatingXp({
    required this.amount,
    required this.statCode,
    required this.color,
    required this.onCompleted,
  });

  final int amount;
  final String statCode;
  final Color color;
  final VoidCallback onCompleted;

  @override
  State<_FloatingXp> createState() => _FloatingXpState();
}

class _FloatingXpState extends State<_FloatingXp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  late final Animation<double> _rise = Tween<double>(
    begin: 0,
    end: -90,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 20),
    TweenSequenceItem(tween: ConstantTween(1), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 40),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCompleted();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(0, _rise.value),
            child: child,
          ),
        );
      },
      child: Align(
        alignment: const Alignment(0, -0.30),
        child: Semantics(
          liveRegion: true,
          label: '+${widget.amount} XP ${widget.statCode}',
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+${widget.amount} XP',
                  style: TextStyle(
                    fontFamily: PixelFonts.heading,
                    fontSize: 26,
                    color: widget.color,
                    shadows: const [
                      Shadow(color: PixelColors.border, offset: Offset(3, 3)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.statCode,
                  style: const TextStyle(
                    fontFamily: PixelFonts.heading,
                    fontSize: 10,
                    color: PixelColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
