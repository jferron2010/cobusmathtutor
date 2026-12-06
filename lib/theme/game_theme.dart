// Dark arcade game theme: deep navy backgrounds, electric
// neon accents, rarity colours, glowing card edges, and
// chunky type. Everything renders from bundled Flutter
// fonts and code drawn shapes, so the app stays offline
// with no downloads. Body text stays light on dark panels
// at comfortable sizes, and question panels are always
// solid so text never sits on the animated background.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../sprites/catalog.dart';

/// Palette constants for the game theme.
class GamePalette {
  static const Color background = Color(0xFF0B0E1A);
  static const Color panel = Color(0xFF161B2E);
  static const Color panelLight = Color(0xFF1E2540);
  static const Color panelBorder = Color(0xFF2E3A5F);
  static const Color neonCyan = Color(0xFF3DF2FF);
  static const Color neonGreen = Color(0xFF7DFF5E);
  static const Color neonPink = Color(0xFFFF4FA3);
  static const Color neonViolet = Color(0xFFC07BFF);
  static const Color gold = Color(0xFFFFD23D);
  static const Color danger = Color(0xFFFF5252);
  static const Color textPrimary = Color(0xFFF2F5FF);
  static const Color textSecondary = Color(0xFFB9C2DE);
  static const Color textMuted = Color(0xFF8FA0C4);
}

/// The app theme in the dark arcade style.
ThemeData gameTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: GamePalette.neonCyan,
        brightness: Brightness.dark,
      ).copyWith(
        surface: GamePalette.panel,
        onSurface: GamePalette.textPrimary,
        primary: GamePalette.neonCyan,
        onPrimary: const Color(0xFF06222B),
        secondary: GamePalette.neonViolet,
        error: GamePalette.danger,
      );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: GamePalette.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: GamePalette.background,
      foregroundColor: GamePalette.textPrimary,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: GamePalette.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    ),
    cardTheme: CardThemeData(
      color: GamePalette.panel,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: GamePalette.panelBorder, width: 1.5),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: GamePalette.textPrimary,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
      ),
      titleLarge: TextStyle(
        color: GamePalette.textPrimary,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
      titleMedium: TextStyle(
        color: GamePalette.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
      bodyLarge: TextStyle(
        color: GamePalette.textPrimary,
        fontSize: 17,
        height: 1.35,
      ),
      bodyMedium: TextStyle(
        color: GamePalette.textSecondary,
        fontSize: 15,
        height: 1.35,
      ),
      bodySmall: TextStyle(
        color: GamePalette.textMuted,
        fontSize: 13,
        height: 1.3,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GamePalette.neonCyan,
        foregroundColor: const Color(0xFF06222B),
        textStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: GamePalette.neonCyan,
        side: const BorderSide(color: GamePalette.neonCyan, width: 1.5),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: GamePalette.neonCyan,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        minimumSize: const Size(48, 48),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GamePalette.panelLight,
      labelStyle: const TextStyle(color: GamePalette.textSecondary),
      hintStyle: const TextStyle(color: GamePalette.textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: GamePalette.panelBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: GamePalette.panelBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: GamePalette.neonCyan, width: 2),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      textColor: GamePalette.textPrimary,
      iconColor: GamePalette.neonCyan,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: GamePalette.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: GamePalette.panelBorder, width: 1.5),
      ),
      titleTextStyle: const TextStyle(
        color: GamePalette.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
      contentTextStyle: const TextStyle(
        color: GamePalette.textSecondary,
        fontSize: 16,
        height: 1.35,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: GamePalette.neonCyan,
      linearTrackColor: GamePalette.panelLight,
    ),
  );
}

/// Glow strength for a rarity, 0 to 1.
double rarityGlow(Rarity rarity) {
  switch (rarity) {
    case Rarity.common:
      return 0.25;
    case Rarity.rare:
      return 0.45;
    case Rarity.epic:
      return 0.65;
    case Rarity.legendary:
      return 0.9;
  }
}

/// A panel with a glowing edge. Pass a rarity for a rarity
/// coloured glow, or an accent colour for a custom glow.
class GameCard extends StatelessWidget {
  final Widget child;
  final Rarity? rarity;
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const GameCard({
    super.key,
    required this.child,
    this.rarity,
    this.accent,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final glowColor = accent ?? rarity?.color ?? GamePalette.panelBorder;
    final glowStrength = rarity != null ? rarityGlow(rarity!) : 0.35;
    final card = Container(
      decoration: BoxDecoration(
        color: GamePalette.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glowColor, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.30 * glowStrength + 0.08),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: card,
      ),
    );
  }
}

/// A filled button with a soft glow and a scale punch on
/// press.
class GlowButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color? color;

  const GlowButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color,
  });

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? GamePalette.neonCyan;
    final enabled = widget.onPressed != null;
    return AnimatedScale(
      scale: _pressed ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 90),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Listener(
          onPointerDown: enabled
              ? (_) => setState(() => _pressed = true)
              : null,
          onPointerUp: enabled
              ? (_) => setState(() => _pressed = false)
              : null,
          onPointerCancel: enabled
              ? (_) => setState(() => _pressed = false)
              : null,
          child: FilledButton(
            onPressed: widget.onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: enabled ? color : GamePalette.panelLight,
              foregroundColor: enabled
                  ? const Color(0xFF06222B)
                  : GamePalette.textMuted,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// A glowing meter bar filled to a fraction.
class MeterBar extends StatelessWidget {
  final double fraction;
  final Color color;
  final double height;

  const MeterBar({
    super.key,
    required this.fraction,
    required this.color,
    this.height = 14,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = fraction.clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: GamePalette.panelLight,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: GamePalette.panelBorder),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: clamped,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// A circular progress ring with a centred label.
class ProgressRing extends StatelessWidget {
  final double fraction;
  final Color color;
  final String label;
  final double size;

  const ProgressRing({
    super.key,
    required this.fraction,
    required this.color,
    required this.label,
    this.size = 54,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(fraction.clamp(0.0, 1.0), color),
          ),
          Text(
            label,
            style: TextStyle(
              color: GamePalette.textPrimary,
              fontSize: size * 0.26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color color;

  const _RingPainter(this.fraction, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final track = Paint()
      ..color = GamePalette.panelLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(centre, radius, track);
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      -math.pi / 2,
      fraction * 2 * math.pi,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.color != color;
}

/// The skill point bank as five glowing pips.
class PointsPips extends StatelessWidget {
  final int points;
  final int cap;

  const PointsPips({super.key, required this.points, this.cap = 5});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < cap; i++)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < points ? GamePalette.gold : GamePalette.panelLight,
                border: Border.all(
                  color: i < points
                      ? GamePalette.gold
                      : GamePalette.panelBorder,
                  width: 1.5,
                ),
                boxShadow: i < points
                    ? [
                        BoxShadow(
                          color: GamePalette.gold.withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.star,
                size: 11,
                color: i < points
                    ? const Color(0xFF4A3200)
                    : GamePalette.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

/// The clean streak meter: a flame with five dots showing
/// progress toward the next skill point.
class StreakMeter extends StatelessWidget {
  final int streak;

  const StreakMeter({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final lit = streak > 0;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department,
              size: 22,
              color: lit ? const Color(0xFFFF8A2A) : GamePalette.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              'Clean streak: $streak',
              style: TextStyle(
                color: lit
                    ? GamePalette.textPrimary
                    : GamePalette.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < streak
                        ? const Color(0xFFFF8A2A)
                        : GamePalette.panelLight,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Run progress across 10 questions, with a shine sweep on
/// each new answer.
class RunProgressBar extends StatefulWidget {
  final int answered;
  final int total;

  const RunProgressBar({super.key, required this.answered, this.total = 10});

  @override
  State<RunProgressBar> createState() => _RunProgressBarState();
}

class _RunProgressBarState extends State<RunProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine;

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void didUpdateWidget(RunProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.answered != oldWidget.answered) {
      _shine.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shine,
      builder: (context, _) {
        return Row(
          children: [
            for (var i = 0; i < widget.total; i++)
              Expanded(
                child: Container(
                  height: 12,
                  margin: EdgeInsets.only(right: i == widget.total - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: i < widget.answered
                        ? GamePalette.neonGreen
                        : GamePalette.panelLight,
                    border: Border.all(color: GamePalette.panelBorder),
                    boxShadow: i < widget.answered
                        ? [
                            BoxShadow(
                              color: GamePalette.neonGreen.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                    gradient: i == widget.answered - 1 && _shine.isAnimating
                        ? LinearGradient(
                            colors: [
                              GamePalette.neonGreen,
                              Colors.white.withValues(
                                alpha: 0.7 * (1 - _shine.value),
                              ),
                              GamePalette.neonGreen,
                            ],
                            stops: [0, _shine.value.clamp(0.05, 0.95), 1],
                          )
                        : null,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Slow drifting grid and particle background, low opacity.
/// One shared widget, cheap to paint, static when the
/// device asks for reduced motion.
class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      _controller?.stop();
    } else {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 24),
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
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: controller == null
                ? CustomPaint(painter: _BackgroundPainter(0))
                : AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) => CustomPaint(
                      painter: _BackgroundPainter(controller.value),
                    ),
                  ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final double t;

  const _BackgroundPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = GamePalette.background,
    );
    final gridPaint = Paint()
      ..color = GamePalette.neonCyan.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    const spacing = 44.0;
    final drift = (t * spacing) % spacing;
    for (var x = -spacing + drift; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = -spacing + drift * 0.6; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    // Capped drifting particles from a fixed seed table.
    final particlePaint = Paint()
      ..color = GamePalette.neonCyan.withValues(alpha: 0.16);
    const seeds = [
      (0.08, 0.12),
      (0.22, 0.66),
      (0.38, 0.30),
      (0.52, 0.82),
      (0.64, 0.18),
      (0.78, 0.52),
      (0.90, 0.36),
      (0.15, 0.88),
      (0.45, 0.55),
      (0.85, 0.78),
      (0.30, 0.45),
      (0.70, 0.92),
    ];
    for (var i = 0; i < seeds.length; i++) {
      final (sx, sy) = seeds[i];
      final rise = (t * (0.5 + i * 0.07)) % 1.0;
      final y = ((sy - rise) % 1.0) * size.height;
      final x = (sx + 0.02 * math.sin(t * 2 * math.pi + i)) * size.width;
      canvas.drawCircle(Offset(x, y), 2.2, particlePaint);
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) => oldDelegate.t != t;
}
