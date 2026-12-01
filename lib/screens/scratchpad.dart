// A freehand scratchpad for showing your work. Draw with a
// finger on a phone or with the mouse on a computer. Undo takes
// away the last stroke, Clear wipes the whole pad. The pad is
// rebuilt fresh for every question, so it clears when moving on.

import 'package:flutter/material.dart';

class Scratchpad extends StatefulWidget {
  const Scratchpad({super.key});

  @override
  State<Scratchpad> createState() => _ScratchpadState();
}

class _ScratchpadState extends State<Scratchpad> {
  final List<List<Offset>> _strokes = [];
  List<Offset>? _currentStroke;

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _currentStroke = null;
    });
  }

  Offset? _toLocal(DragStartDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    return box?.globalToLocal(details.globalPosition);
  }

  Offset? _toLocalUpdate(DragUpdateDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    return box?.globalToLocal(details.globalPosition);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Show your work here',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            TextButton(
              onPressed: _strokes.isEmpty && _currentStroke == null
                  ? null
                  : _undo,
              child: const Text('Undo'),
            ),
            TextButton(
              onPressed: _strokes.isEmpty && _currentStroke == null
                  ? null
                  : _clear,
              child: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: GestureDetector(
            onPanStart: (details) {
              final point = _toLocal(details);
              if (point == null) return;
              setState(() => _currentStroke = [point]);
            },
            onPanUpdate: (details) {
              final point = _toLocalUpdate(details);
              if (point == null || _currentStroke == null) return;
              setState(() => _currentStroke!.add(point));
            },
            onPanEnd: (_) {
              final stroke = _currentStroke;
              if (stroke == null) return;
              setState(() {
                _strokes.add(stroke);
                _currentStroke = null;
              });
            },
            child: CustomPaint(
              painter: _ScratchPainter(_strokes, _currentStroke),
              size: Size.infinite,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScratchPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset>? current;

  _ScratchPainter(this.strokes, this.current);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A237E)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    void drawStroke(List<Offset> points) {
      if (points.isEmpty) return;
      if (points.length == 1) {
        canvas.drawCircle(points.first, 1.5, paint);
        return;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }

    for (final stroke in strokes) {
      drawStroke(stroke);
    }
    if (current != null) drawStroke(current!);
  }

  @override
  bool shouldRepaint(covariant _ScratchPainter oldDelegate) {
    return oldDelegate.strokes != strokes || oldDelegate.current != current;
  }
}
