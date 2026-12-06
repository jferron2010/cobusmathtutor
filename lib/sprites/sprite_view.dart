// Draws one sprite with a high fidelity renderer over the
// original 16 by 16 grids: each cell supersamples 3 by 3,
// corners are cut where the silhouette turns, a bold near
// black outline wraps the shape, cel shading lights the top
// and left bands and shades the bottom and right, seams
// darken where two palette colours meet, rim light in the
// glow colour catches the upper edges, and glow cells burn
// with a near white core inside a soft halo. A rarity aura
// glows behind the sprite. The supersampled art precomputes
// once per sprite in a static cache, so painting stays
// cheap. Locked sprites keep the dark silhouette with glow
// pixels faintly lit, with the same outline and smoothing.
//
// Animation states: idle loops a gentle bob with breathing,
// blinking, and aura pulse. Attack lunges toward the facing
// direction with a slight stretch. Hurt flashes white with a
// decaying shake. Faint drops, tilts, and fades. Victory
// hops twice. One shot states replay when the token
// changes, and settle instantly when settled is true.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'catalog.dart';

/// Dark backdrop colour behind sprites.
const Color spriteBackdrop = Color(0xFF141824);

/// Silhouette colour for locked sprites.
const Color spriteSilhouette = Color(0xFF232733);

/// Bold outline colour around every silhouette.
const Color spriteOutline = Color(0xFF05070D);

enum SpriteAnimState { idle, attack, hurt, faint, victory }

class SpriteView extends StatefulWidget {
  final SpriteDef sprite;
  final double size;
  final bool locked;

  /// Play the idle loop (bob, breathing, blink, aura pulse).
  final bool animated;

  /// The animation state to show. One shot states (attack,
  /// hurt, victory) play once per token, then idle resumes.
  /// Faint plays once and holds its end pose.
  final SpriteAnimState animState;

  /// Change this to replay a one shot state.
  final int animToken;

  /// Settle any running one shot instantly (skip support).
  final bool settled;

  const SpriteView({
    super.key,
    required this.sprite,
    this.size = 72,
    this.locked = false,
    this.animated = false,
    this.animState = SpriteAnimState.idle,
    this.animToken = 0,
    this.settled = false,
  });

  @override
  State<SpriteView> createState() => _SpriteViewState();
}

class _SpriteViewState extends State<SpriteView> with TickerProviderStateMixin {
  AnimationController? _idleController;
  late final AnimationController _oneShotController;

  @override
  void initState() {
    super.initState();
    _oneShotController = AnimationController(vsync: this);
    if (widget.animated || widget.animState != SpriteAnimState.idle) {
      _startIdle();
    }
    if (widget.animState != SpriteAnimState.idle) {
      _playOneShot();
    }
  }

  void _startIdle() {
    _idleController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  void _playOneShot() {
    _oneShotController.duration = switch (widget.animState) {
      SpriteAnimState.attack => const Duration(milliseconds: 550),
      SpriteAnimState.hurt => const Duration(milliseconds: 500),
      SpriteAnimState.victory => const Duration(milliseconds: 750),
      SpriteAnimState.faint => const Duration(milliseconds: 900),
      SpriteAnimState.idle => const Duration(milliseconds: 1),
    };
    if (widget.settled) {
      _oneShotController.value = 1;
    } else {
      _oneShotController.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(SpriteView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animated || widget.animState != SpriteAnimState.idle) {
      _startIdle();
    }
    if (widget.animState != oldWidget.animState ||
        widget.animToken != oldWidget.animToken) {
      if (widget.animState == SpriteAnimState.idle) {
        _oneShotController.stop();
        _oneShotController.value = 0;
      } else {
        _playOneShot();
      }
    } else if (widget.settled && !oldWidget.settled) {
      _oneShotController.stop();
      _oneShotController.value = 1;
    }
  }

  @override
  void dispose() {
    _idleController?.dispose();
    _oneShotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listenable = Listenable.merge([?_idleController, _oneShotController]);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: listenable,
        builder: (context, _) => _buildFrame(),
      ),
    );
  }

  Widget _buildFrame() {
    final size = widget.size;
    final idleT = _idleController?.value ?? 0.0;
    final oneT = _oneShotController.value;
    final state = widget.animState;

    // Idle loop values.
    final bob = widget.animated || state != SpriteAnimState.idle
        ? -size * 0.03 * (0.5 - 0.5 * math.cos(idleT * 2 * math.pi))
        : 0.0;
    final breathe =
        1 +
        0.02 *
            math.sin(idleT * 2 * math.pi) *
            ((widget.animated || state != SpriteAnimState.idle) ? 1 : 0);
    var blink = 0.0;
    if (_idleController != null) {
      // One blink near the end of each 3.2 second loop.
      if (idleT > 0.93) {
        blink = math.sin((idleT - 0.93) / 0.07 * math.pi);
      }
    }
    final pulse = 0.5 - 0.5 * math.cos(idleT * 2 * math.pi);

    // One shot values.
    var dx = 0.0;
    var dy = bob;
    var scaleX = breathe;
    var scaleY = breathe;
    var rotation = 0.0;
    var flash = 0.0;
    var opacity = 1.0;
    var playing = _oneShotController.isAnimating || oneT > 0;

    switch (state) {
      case SpriteAnimState.attack:
        if (playing) {
          final lunge = oneT < 0.35
              ? Curves.easeOut.transform(oneT / 0.35)
              : 1 - Curves.easeInOut.transform((oneT - 0.35) / 0.65);
          dx = size * 0.20 * lunge;
          scaleX *= 1 + 0.10 * lunge;
          scaleY *= 1 - 0.05 * lunge;
        }
      case SpriteAnimState.hurt:
        if (playing) {
          flash = math.sin(oneT * math.pi) * 0.85;
          dx = math.sin(oneT * 42) * (1 - oneT) * size * 0.035;
        }
      case SpriteAnimState.faint:
        final t = Curves.easeIn.transform(oneT);
        dy += size * 0.14 * t;
        rotation = -0.32 * t;
        opacity = 1 - 0.62 * t;
        blink = math.max(blink, t);
      case SpriteAnimState.victory:
        if (playing) {
          dy += -size * 0.11 * math.sin(oneT * 2 * math.pi).abs();
          final punch = 1 + 0.05 * math.sin(oneT * 2 * math.pi).abs();
          scaleX *= punch;
          scaleY *= punch;
        }
      case SpriteAnimState.idle:
        break;
    }

    Widget paint = CustomPaint(
      size: Size.square(size),
      painter: _SpritePainter(
        sprite: widget.sprite,
        locked: widget.locked,
        blink: blink.clamp(0, 1),
        flash: flash.clamp(0, 1),
        pulse: pulse,
        animated: widget.animated || state != SpriteAnimState.idle,
      ),
    );
    if (opacity < 1) {
      paint = Opacity(opacity: opacity, child: paint);
    }
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: rotation,
        child: Transform.scale(scaleX: scaleX, scaleY: scaleY, child: paint),
      ),
    );
  }
}

/// One supersampled subpixel ready to paint.
class _Sub {
  final int x;
  final int y;
  final Color color;
  final bool isGlow;
  final bool glowCore;

  /// Subpixel row inside its cell, 0 top to 2 bottom.
  final int subY;

  const _Sub(this.x, this.y, this.color, this.isGlow, this.glowCore, this.subY);
}

/// Precomputed supersampled art for one sprite.
class _SpriteArt {
  final List<_Sub> subs;
  final List<Offset> glowCentres;

  const _SpriteArt(this.subs, this.glowCentres);
}

final Map<String, _SpriteArt> _artCache = {};

_SpriteArt _artFor(SpriteDef sprite, bool locked) {
  final key = '${sprite.id}|$locked';
  return _artCache.putIfAbsent(key, () => _buildArt(sprite, locked));
}

_SpriteArt _buildArt(SpriteDef sprite, bool locked) {
  // Cell index grid, 16 by 16.
  final cells = List.generate(16, (y) {
    return List.generate(16, (x) => paletteIndexOf(sprite.grid[y][x]));
  });
  int cellAt(int x, int y) {
    if (x < 0 || x > 15 || y < 0 || y > 15) return 0;
    return cells[y][x];
  }

  // Filled mask at 48 by 48 with corner cuts: a corner
  // subpixel drops out when the diagonal cell is empty and
  // at least one orthogonal neighbour cell is empty, which
  // rounds stair steps into crisp diagonals.
  const n = 48;
  final filled = List.generate(n, (_) => List<bool>.filled(n, false));
  for (var y = 0; y < 16; y++) {
    for (var x = 0; x < 16; x++) {
      if (cells[y][x] == 0) continue;
      for (var sy = 0; sy < 3; sy++) {
        for (var sx = 0; sx < 3; sx++) {
          var keep = true;
          final isCornerX = sx != 1;
          final isCornerY = sy != 1;
          if (isCornerX && isCornerY) {
            final dx = sx == 0 ? -1 : 1;
            final dy = sy == 0 ? -1 : 1;
            final diagEmpty = cellAt(x + dx, y + dy) == 0;
            final sideXEmpty = cellAt(x + dx, y) == 0;
            final sideYEmpty = cellAt(x, y + dy) == 0;
            if (diagEmpty && (sideXEmpty || sideYEmpty)) keep = false;
          }
          filled[y * 3 + sy][x * 3 + sx] = keep;
        }
      }
    }
  }
  bool filledAt(int x, int y) {
    if (x < 0 || x >= n || y < 0 || y >= n) return false;
    return filled[y][x];
  }

  int indexAt(int subX, int subY) => cellAt(subX ~/ 3, subY ~/ 3);

  Color baseColor(int index) {
    if (locked) return spriteSilhouette;
    return sprite.palette[index];
  }

  final glow = sprite.glowColor;
  final subs = <_Sub>[];
  final glowCentres = <Offset>[];
  for (var y = 0; y < 16; y++) {
    for (var x = 0; x < 16; x++) {
      if (cells[y][x] != 0 && sprite.glowIndices.contains(cells[y][x])) {
        glowCentres.add(Offset(x + 0.5, y + 0.5));
      }
    }
  }

  for (var subY = 0; subY < n; subY++) {
    for (var subX = 0; subX < n; subX++) {
      if (!filled[subY][subX]) continue;
      final index = indexAt(subX, subY);
      final isGlow = sprite.glowIndices.contains(index);
      final onBoundary =
          !filledAt(subX - 1, subY) ||
          !filledAt(subX + 1, subY) ||
          !filledAt(subX, subY - 1) ||
          !filledAt(subX, subY + 1);
      Color color;
      var glowCore = false;
      if (isGlow && !onBoundary) {
        // Glow cells burn bright at the centre subpixel.
        glowCore = subX % 3 == 1 && subY % 3 == 1;
        if (locked) {
          color = glow.withValues(alpha: glowCore ? 0.75 : 0.45);
        } else {
          color = glowCore
              ? Color.lerp(sprite.palette[index], Colors.white, 0.70)!
              : Color.lerp(sprite.palette[index], Colors.white, 0.25)!;
        }
      } else if (onBoundary) {
        color = spriteOutline;
      } else {
        color = baseColor(index);
        final above = indexAt(subX, subY - 1);
        final below = indexAt(subX, subY + 1);
        final left = indexAt(subX - 1, subY);
        final right = indexAt(subX + 1, subY);
        // Rim light just under the top outline.
        final underTopOutline =
            filledAt(subX, subY - 1) && !filledAt(subX, subY - 2);
        if (!locked && underTopOutline && !isGlow) {
          color = Color.lerp(color, glow, 0.45)!;
        } else if (above != index || left != index) {
          color = Color.lerp(color, Colors.white, locked ? 0.10 : 0.28)!;
        } else if (below != index || right != index) {
          color = Color.lerp(color, Colors.black, locked ? 0.18 : 0.30)!;
        }
        // Armour seam where two palette colours meet.
        if (!locked &&
            ((right != index && right != 0 && subX % 3 == 2) ||
                (below != index && below != 0 && subY % 3 == 2))) {
          color = Color.lerp(color, Colors.black, 0.22)!;
        }
      }
      subs.add(_Sub(subX, subY, color, isGlow, glowCore, subY % 3));
    }
  }
  return _SpriteArt(subs, glowCentres);
}

class _SpritePainter extends CustomPainter {
  final SpriteDef sprite;
  final bool locked;
  final double blink;
  final double flash;
  final double pulse;
  final bool animated;

  const _SpritePainter({
    required this.sprite,
    required this.locked,
    required this.blink,
    required this.flash,
    required this.pulse,
    required this.animated,
  });

  double get _auraAlpha {
    final base = switch (sprite.rarity) {
      Rarity.common => 0.10,
      Rarity.rare => 0.16,
      Rarity.epic => 0.22,
      Rarity.legendary => 0.30,
    };
    final lockedScale = locked ? 0.35 : 1.0;
    final breathe = animated ? 0.06 * pulse : 0.0;
    return (base + breathe) * lockedScale;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final art = _artFor(sprite, locked);
    final glow = sprite.glowColor;
    final centre = Offset(size.width / 2, size.height / 2);

    // Rarity aura behind the sprite.
    final auraPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              glow.withValues(alpha: _auraAlpha),
              glow.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(center: centre, radius: size.width * 0.52),
          );
    canvas.drawCircle(centre, size.width * 0.52, auraPaint);

    final cell = size.width / 16;
    final sub = cell / 3;

    // Soft halos around glow cells, under the body.
    if (!locked) {
      final haloPaint = Paint()
        ..shader =
            RadialGradient(
              colors: [
                glow.withValues(alpha: 0.30 + 0.12 * pulse),
                glow.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset.zero, radius: cell * 1.1),
            );
      for (final gc in art.glowCentres) {
        canvas.save();
        canvas.translate(gc.dx * cell, gc.dy * cell);
        canvas.drawCircle(Offset.zero, cell * 1.1, haloPaint);
        canvas.restore();
      }
    }

    final paint = Paint();
    for (final s in art.subs) {
      var color = s.color;
      if (s.isGlow && blink > 0) {
        // Blinking squashes and dims glow cells.
        if (s.subY != 1 && blink > 0.55) continue;
        color = Color.lerp(color, spriteSilhouette, blink * 0.8)!;
      }
      if (flash > 0) {
        color = Color.lerp(color, Colors.white, flash)!;
      }
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(s.x * sub, s.y * sub, sub + 0.6, sub + 0.6),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SpritePainter oldDelegate) {
    return oldDelegate.sprite != sprite ||
        oldDelegate.locked != locked ||
        oldDelegate.blink != blink ||
        oldDelegate.flash != flash ||
        oldDelegate.pulse != pulse ||
        oldDelegate.animated != animated;
  }
}
