// Widgets that render animated worked example visuals: column
// arithmetic on paper, fraction bars, number lines, tiles, dot
// groups, grids, working lines and drawn diagrams. Everything
// is drawn in app, so the player works fully offline.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import 'frames.dart';

/// Renders any animation visual.
class AnimatedVisualWidget extends StatelessWidget {
  final Object visual;

  const AnimatedVisualWidget({super.key, required this.visual});

  @override
  Widget build(BuildContext context) {
    final v = visual;
    if (v is ColumnVisual) return _ColumnView(visual: v);
    if (v is BarsVisual) return _BarsView(visual: v);
    if (v is NumberLineVisual) return _NumberLineView(visual: v);
    if (v is TilesVisual) return _TilesView(visual: v);
    if (v is DotsVisual) return _DotsView(visual: v);
    if (v is GridVisual) return _GridView(visual: v);
    if (v is LinesVisual) return _LinesView(visual: v);
    if (v is ShapeVisual) return _ShapeView(visual: v);
    return const SizedBox.shrink();
  }
}

// -----------------------------------------------------------------
// Column arithmetic
// -----------------------------------------------------------------

class _ColumnView extends StatelessWidget {
  final ColumnVisual visual;

  const _ColumnView({required this.visual});

  @override
  Widget build(BuildContext context) {
    const cellWidth = 26.0;
    const fontSize = 24.0;
    final colorScheme = Theme.of(context).colorScheme;
    Widget cell(AnimCell c) {
      final isCarry = c.style == CellStyle.carry;
      final isHighlight = c.style == CellStyle.highlight;
      return SizedBox(
        width: cellWidth,
        child: Text(
          c.ch,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isCarry ? 14 : fontSize,
            fontFamily: 'monospace',
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            color: isHighlight
                ? colorScheme.primary
                : isCarry
                    ? colorScheme.secondary
                    : null,
          ),
        ),
      );
    }

    Widget row(List<AnimCell> cells, {bool underline = false}) {
      final content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (final c in cells) cell(c)],
      );
      if (!underline) return content;
      return Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: colorScheme.onSurface,
              width: 2,
            ),
          ),
        ),
        child: content,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < visual.rows.length; i++)
          row(
            visual.rows[i],
            underline: i == visual.underlineAfter ||
                i == visual.underlineAfter2 ||
                visual.underlineRows.contains(i),
          ),
        if (visual.note != null) ...[
          const SizedBox(height: 8),
          Text(
            visual.note!,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------
// Fraction bars
// -----------------------------------------------------------------

class _BarsView extends StatelessWidget {
  final BarsVisual visual;

  const _BarsView({required this.visual});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = [
      colorScheme.primary,
      colorScheme.secondary,
      Colors.amber.shade700,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var b = 0; b < visual.bars.length; b++) ...[
          _BarRow(bar: visual.bars[b], color: palette[b % palette.length]),
          const SizedBox(height: 6),
        ],
        if (visual.resultLabel != null) ...[
          const SizedBox(height: 4),
          Text(
            visual.resultLabel!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ],
    );
  }
}

class _BarRow extends StatelessWidget {
  final BarSpec bar;
  final Color color;

  const _BarRow({required this.bar, required this.color});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 44,
          decoration: BoxDecoration(
            border: Border.all(
              color: bar.highlighted ? color : colorScheme.outline,
              width: bar.highlighted ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              for (var i = 0; i < bar.segments; i++)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: i < bar.shaded
                          ? color
                          : i < bar.shaded + bar.secondShaded
                              ? colorScheme.secondary
                              : colorScheme.surfaceContainerHighest,
                      border: Border(
                        right: i < bar.segments - 1
                            ? BorderSide(color: colorScheme.outline)
                            : BorderSide.none,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (bar.label.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(bar.label, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------
// Number line
// -----------------------------------------------------------------

class _NumberLineView extends StatelessWidget {
  final NumberLineVisual visual;

  const _NumberLineView({required this.visual});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      width: double.infinity,
      child: CustomPaint(
        painter: _NumberLinePainter(
          visual: visual,
          primary: Theme.of(context).colorScheme.primary,
          onSurface: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _NumberLinePainter extends CustomPainter {
  final NumberLineVisual visual;
  final Color primary;
  final Color onSurface;

  _NumberLinePainter({
    required this.visual,
    required this.primary,
    required this.onSurface,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.55;
    final left = 16.0;
    final right = size.width - 16.0;
    double xFor(double v) {
      final t = (v - visual.min) / (visual.max - visual.min);
      return left + t * (right - left);
    }

    final linePaint = Paint()
      ..color = onSurface
      ..strokeWidth = 2;
    canvas.drawLine(Offset(left, y), Offset(right, y), linePaint);
    // Arrowheads on the ends.
    for (final end in [left, right]) {
      final dir = end == left ? -1.0 : 1.0;
      canvas.drawLine(
        Offset(end, y),
        Offset(end - dir * 8, y - 5),
        linePaint,
      );
      canvas.drawLine(
        Offset(end, y),
        Offset(end - dir * 8, y + 5),
        linePaint,
      );
    }
    // End labels.
    _drawText(canvas, fmtNum(visual.min), Offset(left, y + 14), 12, onSurface);
    _drawText(canvas, fmtNum(visual.max), Offset(right - 28, y + 14), 12, onSurface);
    // Jump arrow.
    if (visual.arrowFrom != null && visual.arrowTo != null) {
      final from = xFor(visual.arrowFrom!);
      final to = xFor(visual.arrowTo!);
      final arrowPaint = Paint()
        ..color = primary
        ..strokeWidth = 2.5;
      final midY = y - 34;
      canvas.drawLine(Offset(from, y - 8), Offset(from, midY), arrowPaint);
      canvas.drawLine(Offset(from, midY), Offset(to, midY), arrowPaint);
      canvas.drawLine(Offset(to, midY), Offset(to, y - 8), arrowPaint);
      final dir = to > from ? 1.0 : -1.0;
      canvas.drawLine(
        Offset(to, y - 8),
        Offset(to - dir * 7, y - 15),
        arrowPaint,
      );
      canvas.drawLine(
        Offset(to, y - 8),
        Offset(to + dir * 7, y - 15),
        arrowPaint,
      );
      if (visual.arrowLabel != null) {
        _drawText(
          canvas,
          visual.arrowLabel!,
          Offset((from + to) / 2 - 30, 2),
          13,
          primary,
          bold: true,
        );
      }
    }
    // Points.
    for (final p in visual.points) {
      final x = xFor(p.value);
      final dotPaint = Paint()
        ..color = p.highlighted
            ? primary
            : p.dim
                ? onSurface.withValues(alpha: 0.35)
                : onSurface;
      canvas.drawCircle(
        Offset(x, y),
        p.highlighted ? 8 : 6,
        dotPaint,
      );
      _drawText(
        canvas,
        p.label,
        Offset(x - 20, y - 30),
        13,
        p.highlighted ? primary : onSurface,
        bold: p.highlighted,
        width: 40,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    double size,
    Color color, {
    bool bold = false,
    double width = 60,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _NumberLinePainter old) => old.visual != visual;
}

// -----------------------------------------------------------------
// Tiles
// -----------------------------------------------------------------

class _TilesView extends StatelessWidget {
  final TilesVisual visual;

  const _TilesView({required this.visual});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final row in visual.rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final tile in row)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: tile.state == TileState.highlight
                          ? colorScheme.primaryContainer
                          : tile.state == TileState.dim
                              ? colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.5)
                              : colorScheme.surfaceContainerHighest,
                      border: Border.all(
                        color: tile.state == TileState.highlight
                            ? colorScheme.primary
                            : colorScheme.outline,
                        width: tile.state == TileState.highlight ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tile.label,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: tile.state == TileState.highlight
                            ? FontWeight.bold
                            : FontWeight.normal,
                        decoration: tile.state == TileState.crossed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: tile.state == TileState.dim
                            ? colorScheme.onSurface.withValues(alpha: 0.5)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (visual.runningTotal != null)
          Text(
            visual.runningTotal!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------
// Dot groups
// -----------------------------------------------------------------

class _DotsView extends StatelessWidget {
  final DotsVisual visual;

  const _DotsView({required this.visual});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final group in visual.groups) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < group.count; i++)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < group.shaded
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest,
                    border: Border.all(
                      color: group.highlighted
                          ? colorScheme.primary
                          : colorScheme.outline,
                    ),
                  ),
                ),
            ],
          ),
          if (group.label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              group.label,
              style: TextStyle(
                fontWeight: group.highlighted
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ],
          const SizedBox(height: 10),
        ],
        if (visual.countLabel != null)
          Text(
            visual.countLabel!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------
// Grids
// -----------------------------------------------------------------

class _GridView extends StatelessWidget {
  final GridVisual visual;

  const _GridView({required this.visual});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    Color cellColor(GridCellState state) {
      switch (state) {
        case GridCellState.empty:
          return colorScheme.surfaceContainerHighest;
        case GridCellState.col:
          return colorScheme.primary.withValues(alpha: 0.55);
        case GridCellState.row:
          return colorScheme.secondary.withValues(alpha: 0.55);
        case GridCellState.both:
          return colorScheme.tertiary.withValues(alpha: 0.7);
        case GridCellState.highlight:
          return colorScheme.primary;
        case GridCellState.dim:
          return colorScheme.surfaceContainerHighest.withValues(alpha: 0.4);
      }
    }

    return Column(
      children: [
        if (visual.colLabel != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(visual.colLabel!, textAlign: TextAlign.center),
          ),
        Table(
          defaultColumnWidth: FixedColumnWidth(visual.cellSize),
          children: [
            for (final row in visual.cells)
              TableRow(
                children: [
                  for (final cell in row)
                    Padding(
                      padding: const EdgeInsets.all(1),
                      child: Container(
                        height: visual.cellSize,
                        color: cellColor(cell),
                      ),
                    ),
                ],
              ),
          ],
        ),
        if (visual.rowLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(visual.rowLabel!, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------
// Working lines
// -----------------------------------------------------------------

class _LinesView extends StatelessWidget {
  final LinesVisual visual;

  const _LinesView({required this.visual});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < visual.lines.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: i == visual.highlightLine
                  ? colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              visual.lines[i],
              style: TextStyle(
                fontSize: 18,
                fontWeight: i == visual.highlightLine
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------
// Drawn diagrams
// -----------------------------------------------------------------

class _ShapeView extends StatelessWidget {
  final ShapeVisual visual;

  const _ShapeView({required this.visual});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      width: double.infinity,
      child: CustomPaint(
        painter: _ShapePainter(
          visual: visual,
          primary: Theme.of(context).colorScheme.primary,
          secondary: Theme.of(context).colorScheme.secondary,
          tertiary: Theme.of(context).colorScheme.tertiary,
          onSurface: Theme.of(context).colorScheme.onSurface,
          surface: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final ShapeVisual visual;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color onSurface;
  final Color surface;

  _ShapePainter({
    required this.visual,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.onSurface,
    required this.surface,
  });

  Paint get _line => Paint()
    ..color = onSurface
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  Paint get _fill => Paint()
    ..color = primary.withValues(alpha: 0.18)
    ..style = PaintingStyle.fill;

  Paint get _accentLine => Paint()
    ..color = primary
    ..strokeWidth = 3.5
    ..style = PaintingStyle.stroke;

  Paint get _accentFill => Paint()
    ..color = primary
    ..style = PaintingStyle.fill;

  void _text(
    Canvas canvas,
    String text,
    Offset offset,
    double size, {
    Color? color,
    bool bold = false,
    double width = 120,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color ?? onSurface,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    painter.paint(canvas, offset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    switch (visual.kind) {
      case 'triangle':
        _triangle(canvas, size);
      case 'rectangle':
        _perimeter(canvas, size);
      case 'parallelogram':
        _parallelogram(canvas, size);
      case 'trapezoid':
        _trapezoid(canvas, size);
      case 'circle':
        _circle(canvas, size, diameter: false);
      case 'circleD':
        _circle(canvas, size, diameter: true);
      case 'cylinder':
        _cylinder(canvas, size);
      case 'cylinderNet':
        _cylinderNet(canvas, size);
      case 'box':
        _box(canvas, size);
      case 'net':
        _net(canvas, size);
      case 'square':
        _square(canvas, size);
      case 'angle':
        _angle(canvas, size);
      case 'coord':
        _coord(canvas, size, fourQuadrants: false);
      case 'coord4':
        _coord(canvas, size, fourQuadrants: true);
      case 'scale':
        _scale(canvas, size);
      case 'barChart':
        _barChart(canvas, size);
      case 'lineChart':
        _lineChart(canvas, size);
      case 'pie':
        _pie(canvas, size);
    }
  }

  void _triangle(Canvas canvas, Size size) {
    final a = Offset(size.width * 0.18, size.height * 0.82);
    final b = Offset(size.width * 0.82, size.height * 0.82);
    final c = Offset(size.width * 0.5, size.height * 0.18);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    canvas.drawPath(path, _fill);
    canvas.drawPath(path, _line);
    _text(canvas, '${fmtNum(visual.a)}°', Offset(a.dx + 8, a.dy - 34), 15, bold: true);
    _text(canvas, '${fmtNum(visual.b)}°', Offset(b.dx - 44, b.dy - 34), 15, bold: true);
    final third = visual.stage >= 2 ? '${fmtNum(visual.c)}°' : '?';
    _text(
      canvas,
      third,
      Offset(c.dx - 8, c.dy + 8),
      16,
      color: visual.stage >= 2 ? primary : onSurface,
      bold: true,
    );
    if (visual.stage >= 1) {
      _text(
        canvas,
        '${fmtNum(visual.a)} + ${fmtNum(visual.b)} = ${fmtNum(visual.a + visual.b)}',
        Offset(size.width * 0.28, size.height * 0.88),
        14,
        color: primary,
        bold: true,
        width: 200,
      );
    }
  }

  void _perimeter(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * 0.2,
      size.height * 0.2,
      size.width * 0.6,
      size.height * 0.55,
    );
    canvas.drawRect(rect, _fill);
    canvas.drawRect(rect, _line);
    final sides = [
      (rect.topCenter, '${fmtNum(visual.a)} cm', 0),
      (rect.centerRight, '${fmtNum(visual.b)} cm', 1),
      (rect.bottomCenter, '${fmtNum(visual.a)} cm', 2),
      (rect.centerLeft, '${fmtNum(visual.b)} cm', 3),
    ];
    for (final side in sides) {
      final isHi = visual.highlight == side.$3 && visual.stage > 0;
      final paint = isHi ? _accentLine : _line;
      final p = side.$1;
      if (side.$3 == 0) {
        canvas.drawLine(
          Offset(rect.left, rect.top),
          Offset(rect.right, rect.top),
          paint,
        );
        _text(canvas, side.$2, Offset(p.dx - 20, p.dy - 26), 13, color: isHi ? primary : onSurface, bold: isHi);
      } else if (side.$3 == 1) {
        canvas.drawLine(
          Offset(rect.right, rect.top),
          Offset(rect.right, rect.bottom),
          paint,
        );
        _text(canvas, side.$2, Offset(p.dx + 6, p.dy - 8), 13, color: isHi ? primary : onSurface, bold: isHi);
      } else if (side.$3 == 2) {
        canvas.drawLine(
          Offset(rect.left, rect.bottom),
          Offset(rect.right, rect.bottom),
          paint,
        );
        _text(canvas, side.$2, Offset(p.dx - 20, p.dy + 8), 13, color: isHi ? primary : onSurface, bold: isHi);
      } else {
        canvas.drawLine(
          Offset(rect.left, rect.top),
          Offset(rect.left, rect.bottom),
          paint,
        );
        _text(canvas, side.$2, Offset(p.dx - 52, p.dy - 8), 13, color: isHi ? primary : onSurface, bold: isHi);
      }
    }
  }

  void _parallelogram(Canvas canvas, Size size) {
    final shift = size.width * 0.14;
    final top = size.height * 0.25;
    final bottom = size.height * 0.75;
    final left = size.width * 0.28;
    final right = size.width * 0.78;
    final path = Path()
      ..moveTo(left + shift, top)
      ..lineTo(right + shift, top)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(path, _fill);
    canvas.drawPath(path, _line);
    if (visual.stage >= 1) {
      _text(canvas, 'base ${fmtNum(visual.a)} cm', Offset(size.width * 0.38, bottom + 8), 14, bold: true);
    }
    if (visual.stage >= 2) {
      final dashed = Paint()
        ..color = primary
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(left + shift + (right - left) / 2, top),
        Offset(left + (right - left) / 2, bottom),
        dashed,
      );
      _text(canvas, 'height ${fmtNum(visual.b)} cm', Offset(size.width * 0.62, size.height * 0.45), 14, color: primary, bold: true);
    }
  }

  void _trapezoid(Canvas canvas, Size size) {
    final top = size.height * 0.25;
    final bottom = size.height * 0.75;
    final topLeft = size.width * 0.32;
    final topRight = size.width * 0.68;
    final bottomLeft = size.width * 0.16;
    final bottomRight = size.width * 0.84;
    final path = Path()
      ..moveTo(topLeft, top)
      ..lineTo(topRight, top)
      ..lineTo(bottomRight, bottom)
      ..lineTo(bottomLeft, bottom)
      ..close();
    canvas.drawPath(path, _fill);
    canvas.drawPath(path, _line);
    _text(canvas, '${fmtNum(visual.b)} cm', Offset(size.width * 0.44, top - 22), 14, bold: true);
    _text(canvas, '${fmtNum(visual.a)} cm', Offset(size.width * 0.42, bottom + 8), 14, bold: true);
    if (visual.stage >= 1) {
      final dashed = Paint()
        ..color = primary
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(size.width * 0.5, top),
        Offset(size.width * 0.5, bottom),
        dashed,
      );
      _text(canvas, 'height ${fmtNum(visual.c)} cm', Offset(size.width * 0.54, size.height * 0.45), 14, color: primary, bold: true);
    }
  }

  void _circle(Canvas canvas, Size size, {required bool diameter}) {
    final center = Offset(size.width * 0.42, size.height * 0.5);
    final radius = size.height * 0.34;
    canvas.drawCircle(center, radius, _fill);
    canvas.drawCircle(center, radius, _line);
    canvas.drawCircle(center, 3, _accentFill);
    if (diameter) {
      canvas.drawLine(
        Offset(center.dx - radius, center.dy),
        Offset(center.dx + radius, center.dy),
        _accentLine,
      );
      _text(canvas, 'd = ${fmtNum(visual.a * 2)} cm', Offset(center.dx - 30, center.dy - 26), 14, color: primary, bold: true);
    } else {
      canvas.drawLine(center, Offset(center.dx + radius, center.dy), _accentLine);
      _text(canvas, 'r = ${fmtNum(visual.a)} cm', Offset(center.dx + radius * 0.3, center.dy - 24), 14, color: primary, bold: true);
    }
    if (visual.stage >= 1) {
      _text(
        canvas,
        diameter
            ? '2 × ${fmtNum(visual.a)} = ${fmtNum(visual.a * 2)}'
            : '${fmtNum(visual.a)}² = ${fmtNum(visual.a * visual.a)}',
        Offset(size.width * 0.68, size.height * 0.4),
        14,
        color: primary,
        bold: true,
        width: 110,
      );
    }
  }

  void _cylinder(Canvas canvas, Size size) {
    final cx = size.width * 0.42;
    final topY = size.height * 0.28;
    final bottomY = size.height * 0.78;
    final rx = size.width * 0.2;
    final ry = size.height * 0.07;
    final body = Path()
      ..moveTo(cx - rx, topY)
      ..lineTo(cx - rx, bottomY)
      ..addArc(Rect.fromCenter(center: Offset(cx, bottomY), width: rx * 2, height: ry * 2), math.pi, math.pi)
      ..lineTo(cx + rx, topY);
    canvas.drawPath(body, _fill);
    canvas.drawPath(body, _line);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, topY), width: rx * 2, height: ry * 2),
      _line,
    );
    _text(canvas, 'r = ${fmtNum(visual.a)} cm', Offset(cx - rx - 10, topY - 26), 14, color: primary, bold: true);
    _text(canvas, 'h = ${fmtNum(visual.b)} cm', Offset(cx + rx + 6, (topY + bottomY) / 2), 14, bold: true);
    if (visual.stage >= 1) {
      _text(
        canvas,
        '3.14 × ${fmtNum(visual.a)}² = ${fmtNum(3.14 * visual.a * visual.a)}',
        Offset(size.width * 0.66, size.height * 0.42),
        13,
        color: primary,
        bold: true,
        width: 110,
      );
    }
  }

  void _cylinderNet(Canvas canvas, Size size) {
    final circleR = size.height * 0.16;
    final c1 = Offset(size.width * 0.2, size.height * 0.3);
    final c2 = Offset(size.width * 0.2, size.height * 0.72);
    canvas.drawCircle(c1, circleR, _fill);
    canvas.drawCircle(c1, circleR, _line);
    canvas.drawCircle(c2, circleR, _fill);
    canvas.drawCircle(c2, circleR, _line);
    final rect = Rect.fromLTWH(
      size.width * 0.42,
      size.height * 0.22,
      size.width * 0.42,
      size.height * 0.56,
    );
    canvas.drawRect(rect, _fill);
    canvas.drawRect(rect, _line);
    if (visual.stage >= 1) {
      _text(canvas, '2 circles: 56.52', Offset(size.width * 0.3, size.height * 0.06), 13, color: primary, bold: true, width: 140);
    }
    if (visual.stage >= 2) {
      _text(canvas, 'Side: 188.4', Offset(size.width * 0.52, size.height * 0.86), 13, color: primary, bold: true, width: 120);
    }
    if (visual.stage >= 3) {
      _text(canvas, 'Total: 244.92', Offset(size.width * 0.52, size.height * 0.06), 13, color: primary, bold: true, width: 120);
    }
  }

  void _box(Canvas canvas, Size size) {
    final front = Rect.fromLTWH(
      size.width * 0.24,
      size.height * 0.32,
      size.width * 0.4,
      size.height * 0.48,
    );
    final depth = Offset(size.width * 0.12, -size.height * 0.14);
    final back = front.shift(depth);
    canvas.drawRect(front, _fill);
    canvas.drawRect(front, _line);
    canvas.drawRect(back, _line);
    canvas.drawLine(front.topLeft, back.topLeft, _line);
    canvas.drawLine(front.topRight, back.topRight, _line);
    canvas.drawLine(front.bottomRight, back.bottomRight, _line);
    _text(canvas, '${fmtNum(visual.a)} cm', Offset(front.center.dx - 16, front.bottom + 6), 13, bold: true);
    _text(canvas, '${fmtNum(visual.b)} cm', Offset(front.right + 6, front.center.dy - 8), 13, bold: true);
    _text(canvas, '${fmtNum(visual.c)} cm', Offset(back.right + 4, back.top - 4), 13, bold: true);
    if (visual.stage >= 1) {
      // Grid lines on the front face: 5 across, 4 down.
      for (var i = 1; i < 5; i++) {
        final x = front.left + front.width * i / 5;
        canvas.drawLine(Offset(x, front.top), Offset(x, front.bottom), _line);
      }
      for (var i = 1; i < 4; i++) {
        final y = front.top + front.height * i / 4;
        canvas.drawLine(Offset(front.left, y), Offset(front.right, y), _line);
      }
      _text(canvas, 'One layer: 5 × 4 = 20', Offset(size.width * 0.68, size.height * 0.4), 13, color: primary, bold: true, width: 110);
    }
    if (visual.stage >= 2) {
      _text(canvas, '3 layers: 20 × 3 = 60', Offset(size.width * 0.68, size.height * 0.55), 13, color: primary, bold: true, width: 110);
    }
  }

  void _net(Canvas canvas, Size size) {
    // Rectangular prism net: centre face l by w, top and bottom
    // l by h, left and right w by h.
    final l = visual.a;
    final w = visual.b;
    final h = visual.c;
    final unit = size.height * 0.16;
    final cx = size.width * 0.42;
    final cy = size.height * 0.5;
    final faces = <(Rect, String, int)>[
      (Rect.fromCenter(center: Offset(cx, cy), width: l * unit / 2, height: w * unit / 2), '${fmtNum(l)} × ${fmtNum(w)}', 1),
      (Rect.fromCenter(center: Offset(cx, cy - (w + h) * unit / 4), width: l * unit / 2, height: h * unit / 2), '${fmtNum(l)} × ${fmtNum(h)}', 2),
      (Rect.fromCenter(center: Offset(cx, cy + (w + h) * unit / 4), width: l * unit / 2, height: h * unit / 2), '${fmtNum(l)} × ${fmtNum(h)}', 2),
      (Rect.fromCenter(center: Offset(cx - (l + w) * unit / 4, cy), width: w * unit / 2, height: w * unit / 2), '${fmtNum(w)} × ${fmtNum(h)}', 3),
      (Rect.fromCenter(center: Offset(cx + (l + w) * unit / 4, cy), width: w * unit / 2, height: w * unit / 2), '${fmtNum(w)} × ${fmtNum(h)}', 3),
    ];
    for (final face in faces) {
      final highlighted = visual.stage == face.$3;
      canvas.drawRect(face.$1, highlighted ? _accentFill : _fill);
      canvas.drawRect(face.$1, highlighted ? _accentLine : _line);
      _text(
        canvas,
        face.$2,
        Offset(face.$1.center.dx - 18, face.$1.center.dy - 8),
        11,
        color: highlighted ? Colors.white : onSurface,
        width: 50,
      );
    }
  }

  void _square(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.48),
      width: size.height * 0.55,
      height: size.height * 0.55,
    );
    canvas.drawRect(rect, _fill);
    canvas.drawRect(rect, _line);
    if (visual.stage >= 1) {
      // Equal side ticks.
      for (final mid in [
        rect.topCenter,
        rect.bottomCenter,
        rect.centerLeft,
        rect.centerRight,
      ]) {
        canvas.drawCircle(mid, 4, _accentFill);
      }
      _text(canvas, 'All sides equal', Offset(size.width * 0.34, rect.bottom + 10), 14, color: primary, bold: true, width: 140);
    }
    if (visual.stage >= 2) {
      _text(canvas, 'All angles 90°', Offset(size.width * 0.36, rect.top - 24), 14, color: primary, bold: true, width: 140);
    }
  }

  void _angle(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.3, size.height * 0.75);
    final len = size.height * 0.55;
    final right = Offset(origin.dx + len, origin.dy);
    final up = Offset(origin.dx, origin.dy - len);
    canvas.drawLine(origin, right, _line);
    canvas.drawLine(origin, up, _line);
    // The split ray at the known angle from the base.
    final angle = visual.a * math.pi / 180;
    final split = Offset(
      origin.dx + len * math.cos(angle),
      origin.dy - len * math.sin(angle),
    );
    if (visual.stage >= 1) {
      canvas.drawLine(origin, split, _accentLine);
      _text(canvas, '${fmtNum(visual.a)}°', Offset(origin.dx + len * 0.32, origin.dy - len * 0.32), 15, color: primary, bold: true);
    }
    if (visual.stage >= 2) {
      _text(
        canvas,
        '${fmtNum(visual.b - visual.a)}°',
        Offset(origin.dx + len * 0.12, origin.dy - len * 0.62),
        15,
        color: primary,
        bold: true,
      );
    }
    _text(canvas, '${fmtNum(visual.b)}° in all', Offset(size.width * 0.58, size.height * 0.8), 14, bold: true, width: 120);
  }

  void _coord(Canvas canvas, Size size, {required bool fourQuadrants}) {
    final minX = fourQuadrants ? -5.0 : 0.0;
    final maxX = 5.0;
    final minY = fourQuadrants ? -5.0 : 0.0;
    final maxY = 5.0;
    final left = size.width * 0.12;
    final right = size.width * 0.9;
    final top = size.height * 0.08;
    final bottom = size.height * 0.88;
    double xFor(double v) => left + (v - minX) / (maxX - minX) * (right - left);
    double yFor(double v) => bottom - (v - minY) / (maxY - minY) * (bottom - top);
    final gridPaint = Paint()
      ..color = onSurface.withValues(alpha: 0.18)
      ..strokeWidth = 1;
    for (var x = minX; x <= maxX; x++) {
      canvas.drawLine(Offset(xFor(x), top), Offset(xFor(x), bottom), gridPaint);
    }
    for (var y = minY; y <= maxY; y++) {
      canvas.drawLine(Offset(left, yFor(y)), Offset(right, yFor(y)), gridPaint);
    }
    // Axes.
    canvas.drawLine(Offset(left, yFor(0)), Offset(right, yFor(0)), _line);
    canvas.drawLine(Offset(xFor(0), top), Offset(xFor(0), bottom), _line);
    _text(canvas, 'x', Offset(right - 4, yFor(0) + 4), 13, bold: true);
    _text(canvas, 'y', Offset(xFor(0) + 4, top - 4), 13, bold: true);
    final px = xFor(visual.px);
    final py = yFor(visual.py);
    if (visual.stage >= 1) {
      final dashed = Paint()
        ..color = primary
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(px, yFor(0)), Offset(px, py), dashed);
      canvas.drawLine(Offset(xFor(0), py), Offset(px, py), dashed);
    }
    canvas.drawCircle(Offset(px, py), 6, _accentFill);
    _text(canvas, '(${fmtNum(visual.px)}, ${fmtNum(visual.py)})', Offset(px + 8, py - 22), 13, color: primary, bold: true, width: 90);
    final hasTarget = visual.qx != 0 || visual.qy != 0 || visual.stage >= 1;
    if (hasTarget && (visual.qx != visual.px || visual.qy != visual.py)) {
      final qx = xFor(visual.qx);
      final qy = yFor(visual.qy);
      if (visual.stage >= 1) {
        canvas.drawLine(Offset(px, py), Offset(qx, qy), _accentLine);
      }
      if (visual.stage >= 2) {
        canvas.drawCircle(Offset(qx, qy), 6, _accentFill);
        _text(canvas, '(${fmtNum(visual.qx)}, ${fmtNum(visual.qy)})', Offset(qx + 8, qy - 22), 13, color: primary, bold: true, width: 90);
      }
    }
  }

  void _scale(Canvas canvas, Size size) {
    final smallW = size.width * 0.2;
    final bigW = size.width * 0.6;
    final h = size.height * 0.4;
    final small = Rect.fromLTWH(size.width * 0.08, size.height * 0.3, smallW, h);
    canvas.drawRect(small, _fill);
    canvas.drawRect(small, _line);
    _text(canvas, '${fmtNum(visual.a)} cm', Offset(small.center.dx - 16, small.bottom + 6), 13, bold: true);
    if (visual.stage >= 1) {
      final big = Rect.fromLTWH(size.width * 0.34, size.height * 0.3, bigW, h);
      canvas.drawRect(big, _fill);
      canvas.drawRect(big, _accentLine);
      _text(canvas, '${fmtNum(visual.a * visual.b)} cm', Offset(big.center.dx - 16, big.bottom + 6), 13, color: primary, bold: true);
    }
  }

  void _barChart(Canvas canvas, Size size) {
    final values = visual.values;
    final labels = visual.valueLabels;
    if (values.isEmpty) return;
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final left = size.width * 0.1;
    final right = size.width * 0.95;
    final bottom = size.height * 0.82;
    final top = size.height * 0.12;
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), _line);
    canvas.drawLine(Offset(left, top), Offset(left, bottom), _line);
    final slot = (right - left) / values.length;
    for (var i = 0; i < values.length; i++) {
      final barH = (values[i] / maxV) * (bottom - top - 10);
      final barLeft = left + slot * i + slot * 0.2;
      final barRight = left + slot * (i + 1) - slot * 0.2;
      final rect = Rect.fromLTWH(barLeft, bottom - barH, barRight - barLeft, barH);
      final isHi = visual.highlight == i && visual.stage >= 1;
      canvas.drawRect(rect, Paint()..color = isHi ? primary : primary.withValues(alpha: 0.45));
      _text(canvas, labels[i], Offset(barLeft - 4, bottom + 6), 13, bold: isHi, width: slot);
      if (visual.stage >= 2 && isHi) {
        _text(canvas, fmtNum(values[i]), Offset(barLeft, rect.top - 20), 15, color: primary, bold: true, width: slot);
      }
    }
  }

  void _lineChart(Canvas canvas, Size size) {
    final values = visual.values;
    final labels = visual.valueLabels;
    if (values.isEmpty) return;
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final left = size.width * 0.1;
    final right = size.width * 0.95;
    final bottom = size.height * 0.82;
    final top = size.height * 0.14;
    canvas.drawLine(Offset(left, bottom), Offset(right, bottom), _line);
    canvas.drawLine(Offset(left, top), Offset(left, bottom), _line);
    Offset point(int i) {
      final x = left + (right - left) * i / (values.length - 1);
      final y = bottom - (values[i] / maxV) * (bottom - top - 10);
      return Offset(x, y);
    }

    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(point(i).dx, point(i).dy);
    }
    canvas.drawPath(path, _line);
    for (var i = 0; i < values.length; i++) {
      final isHi = visual.highlight == i && visual.stage >= 1;
      canvas.drawCircle(point(i), isHi ? 7 : 5, Paint()..color = isHi ? primary : onSurface);
      _text(canvas, labels[i], Offset(point(i).dx - 12, bottom + 6), 12, bold: isHi, width: 40);
      if (visual.stage >= 2 && (isHi || i == 0)) {
        _text(canvas, fmtNum(values[i]), Offset(point(i).dx - 10, point(i).dy - 22), 13, color: primary, bold: true, width: 40);
      }
    }
  }

  void _pie(Canvas canvas, Size size) {
    final values = visual.values;
    final labels = visual.valueLabels;
    if (values.isEmpty) return;
    final center = Offset(size.width * 0.36, size.height * 0.5);
    final radius = size.height * 0.38;
    final total = values.fold(0.0, (a, b) => a + b);
    final palette = [primary, secondary, tertiary, Colors.amber.shade700];
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * math.pi * 2;
      final paint = Paint()
        ..color = visual.highlight == i && visual.stage >= 1
            ? palette[i % palette.length]
            : palette[i % palette.length].withValues(alpha: 0.55);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        _line,
      );
      final mid = start + sweep / 2;
      final labelPos = Offset(
        center.dx + math.cos(mid) * radius * 1.35,
        center.dy + math.sin(mid) * radius * 1.35 - 8,
      );
      _text(
        canvas,
        '${labels[i]} ${fmtNum(values[i])}%',
        labelPos,
        12,
        color: visual.highlight == i && visual.stage >= 1 ? primary : onSurface,
        bold: visual.highlight == i && visual.stage >= 1,
        width: 90,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter old) => old.visual != visual;
}
