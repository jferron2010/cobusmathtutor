// A video style player for an animated worked example. It
// steps through the frames one at a time, like watching someone
// work the question out on paper. Controls: play, pause, step
// forward, step back, restart, and tappable progress dots to
// jump to any step. The animation is drawn in app, so it works
// fully offline. All user facing text avoids dashes.

import 'dart:async';

import 'package:flutter/material.dart';

import 'frames.dart';
import 'visuals.dart';

class WorkedExamplePlayer extends StatefulWidget {
  final AnimatedExample example;
  final String question;
  final String title;

  const WorkedExamplePlayer({
    super.key,
    required this.example,
    required this.question,
    this.title = 'Watch how it works',
  });

  @override
  State<WorkedExamplePlayer> createState() => _WorkedExamplePlayerState();
}

class _WorkedExamplePlayerState extends State<WorkedExamplePlayer> {
  var _index = 0;
  var _playing = false;
  Timer? _timer;

  @override
  void didUpdateWidget(WorkedExamplePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new example starts at the first frame. Without this, a
    // reused player keeps the old frame index, which can be past
    // the end of a shorter animation. The signature compares the
    // content, not the object, because the lesson screen builds
    // a fresh animation object on every rebuild.
    final oldSig = _signature(oldWidget.example);
    final newSig = _signature(widget.example);
    if (oldSig != newSig) {
      _timer?.cancel();
      _index = 0;
      _playing = false;
    }
  }

  String _signature(AnimatedExample example) {
    return '${example.answer}|${example.frames.length}|'
        '${example.frames.map((f) => f.caption).join('|')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 2000), (_) {
      if (!mounted) return;
      if (_index >= widget.example.frames.length - 1) {
        _pause();
        return;
      }
      setState(() => _index++);
    });
  }

  void _play() {
    if (_index >= widget.example.frames.length - 1) {
      setState(() => _index = 0);
    }
    setState(() => _playing = true);
    _startTimer();
  }

  void _pause() {
    _timer?.cancel();
    if (mounted) setState(() => _playing = false);
  }

  void _stepForward() {
    _pause();
    if (_index < widget.example.frames.length - 1) {
      setState(() => _index++);
    }
  }

  void _stepBack() {
    _pause();
    if (_index > 0) setState(() => _index--);
  }

  void _restart() {
    _pause();
    setState(() => _index = 0);
  }

  void _jumpTo(int index) {
    _pause();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.example.frames;
    final frame = frames[_index];
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  'Step ${_index + 1} of ${frames.length}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.question,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 180),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: AnimatedVisualWidget(visual: frame.visual),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              frame.caption,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (_index + 1) / frames.length,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < frames.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 2,
                    ),
                    child: GestureDetector(
                      onTap: () => _jumpTo(i),
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _index
                              ? colorScheme.primary
                              : i < _index
                                  ? colorScheme.primary.withValues(alpha: 0.45)
                                  : colorScheme.outline.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _restart,
                  icon: const Icon(Icons.replay),
                  tooltip: 'Restart',
                  iconSize: 28,
                ),
                IconButton(
                  onPressed: _index > 0 ? _stepBack : null,
                  icon: const Icon(Icons.skip_previous),
                  tooltip: 'Step back',
                  iconSize: 32,
                ),
                IconButton(
                  onPressed: _playing ? _pause : _play,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  tooltip: _playing ? 'Pause' : 'Play',
                  iconSize: 44,
                  color: colorScheme.primary,
                ),
                IconButton(
                  onPressed: _index < frames.length - 1 ? _stepForward : null,
                  icon: const Icon(Icons.skip_next),
                  tooltip: 'Step forward',
                  iconSize: 32,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
