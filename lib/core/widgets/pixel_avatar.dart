import 'package:flutter/material.dart';
import 'package:naik_level/core/avatar/avatar_catalog.dart';

/// Menampilkan sprite avatar pixel (12x12) tanpa blur.
class PixelAvatar extends StatelessWidget {
  const PixelAvatar({
    required this.avatarId,
    this.size = 64,
    this.semanticLabel,
    super.key,
  });

  final int avatarId;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final sprite = AvatarCatalog.byId(avatarId) ?? AvatarCatalog.all.first;

    return Semantics(
      image: true,
      label: semanticLabel ?? 'Avatar ${sprite.name}',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _AvatarPainter(sprite)),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  const _AvatarPainter(this.sprite);

  final AvatarSprite sprite;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / sprite.rows.length;
    final paint = Paint()..isAntiAlias = false;

    for (var y = 0; y < sprite.rows.length; y++) {
      final row = sprite.rows[y];
      for (var x = 0; x < row.length; x++) {
        final color = sprite.palette.colorFor(row[x]);
        if (color == null) {
          continue;
        }
        paint.color = color;
        // +0.5 mencegah garis tipis antar blok karena pembulatan sub-pixel.
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_AvatarPainter oldDelegate) =>
      oldDelegate.sprite != sprite;
}
