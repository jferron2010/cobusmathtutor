// A scratchpad for showing your work, two ways. Draw mode is
// a freehand pad: draw with a finger on a phone or with the
// mouse on a computer, Undo takes away the last stroke, Clear
// wipes the pad. Type mode is a lined page for typing working
// with the keyboard, with quick keys for maths symbols. Work
// in one mode is kept while using the other, and the chosen
// mode sticks from question to question. The pad is rebuilt
// fresh for every question, so the work itself clears when
// moving on, in both modes.

import 'package:flutter/material.dart';

import '../models.dart';

/// The mode Cobus picked last, kept for the whole session so
/// Type mode does not reset to Draw on every question. The
/// work still clears per question because the pad state is
/// rebuilt for each one.
bool _preferTypeMode = false;

class Scratchpad extends StatefulWidget {
  const Scratchpad({super.key});

  @override
  State<Scratchpad> createState() => _ScratchpadState();
}

class _ScratchpadState extends State<Scratchpad> {
  final List<List<Offset>> _strokes = [];
  List<Offset>? _currentStroke;
  bool _typeMode = _preferTypeMode;
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Refresh the Clear button as typed work comes and goes.
    _textController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _setMode(bool typeMode) {
    setState(() {
      _typeMode = typeMode;
      _preferTypeMode = typeMode;
    });
    if (!typeMode) _focusNode.unfocus();
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
  }

  void _clear() {
    if (_typeMode) {
      _textController.clear();
      return;
    }
    setState(() {
      _strokes.clear();
      _currentStroke = null;
    });
  }

  bool get _canClear => _typeMode
      ? _textController.text.isNotEmpty
      : _strokes.isNotEmpty || _currentStroke != null;

  /// Put a maths symbol in at the cursor, replacing any
  /// selected text, and leave the cursor just after it.
  void _insertKey(String key) {
    final selection = _textController.selection;
    final text = _textController.text;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    _textController.value = TextEditingValue(
      text: text.replaceRange(start, end, key),
      selection: TextSelection.collapsed(offset: start + key.length),
    );
    _focusNode.requestFocus();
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
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            const Text(
              'Show your work here',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Draw'),
                  icon: Icon(Icons.draw),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Type'),
                  icon: Icon(Icons.keyboard),
                ),
              ],
              selected: {_typeMode},
              showSelectedIcon: false,
              onSelectionChanged: (selected) => _setMode(selected.first),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (_typeMode) _buildTypePad() else _buildDrawPad(),
        if (_typeMode) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final key in ['×', '÷', minus, '=', '/', '(', ')'])
                OutlinedButton(
                  onPressed: () => _insertKey(key),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(key, style: const TextStyle(fontSize: 20)),
                ),
            ],
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!_typeMode)
              TextButton(
                onPressed: _strokes.isEmpty && _currentStroke == null
                    ? null
                    : _undo,
                child: const Text('Undo'),
              ),
            TextButton(
              onPressed: _canClear ? _clear : null,
              child: const Text('Clear'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDrawPad() {
    return Container(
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
    );
  }

  Widget _buildTypePad() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _LinedPaperPainter())),
          TextField(
            controller: _textController,
            focusNode: _focusNode,
            expands: true,
            maxLines: null,
            minLines: null,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            enableSuggestions: false,
            scrollPadding: const EdgeInsets.only(bottom: 140),
            style: const TextStyle(fontSize: 20, height: 1.4),
            decoration: const InputDecoration(
              hintText: 'Type your working here',
              border: InputBorder.none,
              contentPadding: EdgeInsets.fromLTRB(12, 8, 12, 8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faint lines like ruled paper, spaced to sit under the
/// typed lines.
class _LinedPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD6DEEE)
      ..strokeWidth = 1;
    // First line sits under the first row of text, then one
    // line per 28 pixels, the typed line height.
    for (var y = 36.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LinedPaperPainter oldDelegate) => false;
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
