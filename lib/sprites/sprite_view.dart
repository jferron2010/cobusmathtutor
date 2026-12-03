// Draws one sprite: crisp pixel rectangles on a dark glow.
// Locked sprites are dark silhouettes with their glow pixels
// faintly lit, so the eyes still shine in the dark. The
// animated form gently bobs and pulses its glow, used on the
// unlock dialog and the sprite detail screen.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'catalog.dart';

/// Dark backdrop colour behind sprites.
const Color spriteBackdrop = Color(0xFF141824);

/// Silhouette colour for locked sprites.
const Color spriteSilhouette = Color(0xFF232733);

class SpriteView extends StatefulWidget {
  final SpriteDef sprite;
  final double size;
  final bool locked;
  final bool animated;

  const SpriteView({
    super.key,
    required this.sprite,
    this.size = 72,
    this.locked = false,
    this.animated = false,
  });

  @override
  State<SpriteView> createState() => _SpriteViewState();
}

class _SpriteViewState extends State<SpriteView>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animated) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return _paint(0);
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final bob = -3.0 * (0.5 - 0.5 * math.cos(t * 2 * math.pi));
        return Transform.translate(
          offset: Offset(0, bob),
          child: _paint(t),
        );
      },
    );
  }

  Widget _paint(double pulse) {
    return CustomPaint(
      size: Size.square(widget.size),
      painter: _SpritePainter(
        sprite: widget.sprite,
        locked: widget.locked,
        pulse: pulse,
        animated: widget.animated,
      ),
    );
  }
}

class _SpritePainter extends CustomPainter {
  final SpriteDef sprite;
  final bool locked;
  final double pulse;
  final bool animated;

  const _SpritePainter({
    required this.sprite,
    required this.locked,
    required this.pulse,
    required this.animated,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final glow = sprite.glowColor;
    // Soft glow behind the sprite. It breathes when animated.
    final breathe = animated ? 0.5 - 0.5 * math.cos(pulse * 2 * math.pi) : 0.0;
    final glowAlpha = locked ? 0.05 : 0.10 + 0.12 * breathe;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          glow.withValues(alpha: glowAlpha),
          glow.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: size.width * 0.48,
        ),
      );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.48,
      glowPaint,
    );

    final cell = size.width / 16;
    final paint = Paint();
    for (var y = 0; y < 16; y++) {
      final row = sprite.grid[y];
      for (var x = 0; x < 16; x++) {
        final index = paletteIndexOf(row[x]);
        if (index == 0) continue;
        final isGlow = sprite.glowIndices.contains(index);
        Color color;
        if (locked) {
          color = isGlow
              ? glow.withValues(alpha: 0.45)
              : spriteSilhouette;
        } else {
          color = sprite.palette[index];
          if (isGlow && animated) {
            color = Color.lerp(color, Colors.white, 0.30 * breathe)!;
          }
        }
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SpritePainter oldDelegate) {
    return oldDelegate.sprite != sprite ||
        oldDelegate.locked != locked ||
        oldDelegate.pulse != pulse ||
        oldDelegate.animated != animated;
  }
}
