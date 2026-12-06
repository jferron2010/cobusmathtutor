// The answering area under a question. Computation topics take
// a typed answer: type, tap Check, one retry after a wrong
// first try, then the worked solution shows. Fractions topics
// and conceptual topics keep the multiple choice options from
// earlier versions, unchanged. Sprite skills layer on top
// without changing normal behaviour: a Hint can hide wrong
// choices or show the first working steps, and an armed
// Second Chance turns a wrong resolution into one more try.
// All user facing text avoids dashes, per the family rule.

import 'package:flutter/material.dart';

import '../answer_check.dart';
import '../models.dart';
import '../theme/game_theme.dart';

const String answerFieldLabel = 'Your answer';
const String answerFieldHint = 'Type your answer';
const String checkButtonLabel = 'Check';
const String emptyAnswerPrompt = 'Type your answer first.';
const String unreadableAnswerPrompt =
    'That is not a number I can read yet. Check it and try again.';
const String retryPrompt = 'Not quite. Check your working and try again.';
const String extraAttemptPrompt = 'Second Chance! One more try.';
const String remainderKeyCaption = 'Tap r for the remainder.';
const String ratioKeyCaption = 'Tap : between the two parts of the ratio.';
const String showHintLabel = 'Show a hint';
const String hideHintLabel = 'Hide hint';
const String firstStepLabel = 'First step';

/// Feedback heading when the answer is right. Word problems
/// name the answer, drills go straight to the working, the
/// same wording earlier versions used.
String correctFeedback(MathExercise e, {required bool showAnswer}) {
  return showAnswer
      ? 'Correct! The answer is ${e.answer}. Here is the working.'
      : 'Correct! Here is the working.';
}

/// Feedback heading when the worked solution is revealed after
/// a wrong answer.
String revealedFeedback(MathExercise e, {required bool showAnswer}) {
  return showAnswer
      ? 'Not quite. The answer is ${e.answer}. Here is the working.'
      : 'Not quite. Here is the working.';
}

class AnswerPanel extends StatefulWidget {
  final MathExercise exercise;

  /// Label for the button that moves on, such as Next question
  /// or Next problem.
  final String nextLabel;

  /// Word problems name the answer in the feedback heading.
  final bool showAnswerInFeedback;

  /// Called once, when the question resolves: whether Cobus
  /// answered correctly before the solution showed, whether
  /// it was a retry comeback, and whether a skill assisted.
  final void Function(QuestionOutcome outcome) onResolved;

  final VoidCallback onNext;

  /// Whether the Next button accepts taps. Battle disables
  /// it while a round animation plays.
  final bool nextEnabled;

  /// Wrong choices a Hint removed. Hidden from the options.
  final Set<String> hiddenOptions;

  /// Working steps a Hint revealed for a typed question.
  final List<String> skillHintSteps;

  /// A skill assisted this question (Hint or Walkthrough).
  /// Second Chance use also marks assistance on its own.
  final bool skillAssisted;

  /// Wrong resolutions an armed Second Chance still covers.
  /// Zero means no extra attempt is armed.
  final int extraAttemptCharges;

  /// Called when an armed Second Chance covers a wrong
  /// resolution and grants another try.
  final VoidCallback? onExtraAttemptUsed;

  /// Called on every real answer attempt, including a wrong
  /// first try that earns the retry. Screens use it to lock
  /// companion swapping while a question is in progress.
  final VoidCallback? onAttempt;

  const AnswerPanel({
    super.key,
    required this.exercise,
    required this.nextLabel,
    required this.showAnswerInFeedback,
    required this.onResolved,
    required this.onNext,
    this.nextEnabled = true,
    this.hiddenOptions = const {},
    this.skillHintSteps = const [],
    this.skillAssisted = false,
    this.extraAttemptCharges = 0,
    this.onExtraAttemptUsed,
    this.onAttempt,
  });

  @override
  State<AnswerPanel> createState() => _AnswerPanelState();
}

class _AnswerPanelState extends State<AnswerPanel> {
  late final AnswerMode _mode = answerModeFor(widget.exercise);

  // Multiple choice state.
  String? _selected;

  // Typed state.
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  int _wrongAttempts = 0;
  String? _prompt;

  bool _resolved = false;
  bool _correct = false;
  bool _showHint = false;
  int _extraAttemptsUsed = 0;
  bool _showExtraPrompt = false;

  final GlobalKey _feedbackKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToFeedback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _feedbackKey.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        alignment: 0.15,
      );
    });
  }

  bool get _extraAttemptAvailable =>
      widget.extraAttemptCharges > _extraAttemptsUsed;

  void _resolve(bool correct) {
    // An armed Second Chance turns a wrong resolution into
    // one more try: typed questions get a single extra try
    // after the normal retry, choices pick again.
    if (!correct && _extraAttemptAvailable) {
      setState(() {
        _extraAttemptsUsed++;
        _selected = null;
        _prompt = null;
        _showExtraPrompt = true;
        _wrongAttempts = 1;
      });
      _controller.clear();
      _focusNode.requestFocus();
      widget.onExtraAttemptUsed?.call();
      _scrollToFeedback();
      return;
    }
    setState(() {
      _resolved = true;
      _correct = correct;
      _prompt = null;
      _showExtraPrompt = false;
    });
    widget.onResolved(
      QuestionOutcome(
        correct: correct,
        comeback: correct && _wrongAttempts == 1,
        skillAssisted: widget.skillAssisted || _extraAttemptsUsed > 0,
      ),
    );
    _scrollToFeedback();
  }

  void _answerChoice(String choice) {
    if (_resolved) return;
    widget.onAttempt?.call();
    setState(() => _selected = choice);
    _resolve(choice == widget.exercise.answer);
  }

  void _checkTyped() {
    if (_resolved) return;
    final verdict = checkTypedAnswer(widget.exercise, _controller.text);
    switch (verdict) {
      case AnswerVerdict.notAnAttempt:
        setState(() {
          _prompt = _controller.text.trim().isEmpty
              ? emptyAnswerPrompt
              : unreadableAnswerPrompt;
        });
        _focusNode.requestFocus();
      case AnswerVerdict.correct:
        widget.onAttempt?.call();
        _resolve(true);
      case AnswerVerdict.wrong:
        widget.onAttempt?.call();
        if (_wrongAttempts == 0) {
          // One retry: keep the show your work pad as it is,
          // clear only the answer field.
          setState(() {
            _wrongAttempts = 1;
            _prompt = null;
          });
          _controller.clear();
          _focusNode.requestFocus();
          _scrollToFeedback();
        } else {
          _resolve(false);
        }
    }
  }

  void _insertKey(String key) {
    final insert = key == 'r' ? ' r ' : key;
    final selection = _controller.selection;
    final text = _controller.text;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, insert),
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
    if (_prompt != null) setState(() => _prompt = null);
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_mode == AnswerMode.multipleChoice)
          ..._buildChoices(context)
        else
          ..._buildTyped(context),
        if (!_resolved && widget.skillHintSteps.isNotEmpty) ...[
          const SizedBox(height: 12),
          GameCard(
            accent: GamePalette.gold,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  firstStepLabel,
                  style: TextStyle(
                    color: GamePalette.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                for (final step in widget.skillHintSteps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $step',
                      style: const TextStyle(
                        color: GamePalette.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (!_resolved) _buildHint(context),
        if (_resolved) ...[
          _buildFeedback(context),
          const SizedBox(height: 16),
          GlowButton(
            onPressed: widget.nextEnabled ? widget.onNext : null,
            child: Text(widget.nextLabel),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildChoices(BuildContext context) {
    final item = widget.exercise;
    return [
      for (final option in item.options)
        if (!widget.hiddenOptions.contains(option))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton.tonal(
              onPressed: _resolved ? null : () => _answerChoice(option),
              style: FilledButton.styleFrom(
                backgroundColor: _resolved && option == item.answer
                    ? GamePalette.neonGreen.withValues(alpha: 0.35)
                    : _resolved && option == _selected
                    ? GamePalette.danger.withValues(alpha: 0.35)
                    : GamePalette.panelLight,
                foregroundColor: GamePalette.textPrimary,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.all(16),
                minimumSize: const Size(48, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: _resolved && option == item.answer
                        ? GamePalette.neonGreen
                        : GamePalette.panelBorder,
                    width: 1.5,
                  ),
                ),
              ),
              child: Text(option, style: const TextStyle(fontSize: 18)),
            ),
          ),
    ];
  }

  List<Widget> _buildTyped(BuildContext context) {
    final keys = quickKeysFor(widget.exercise);
    return [
      TextField(
        key: const Key('answerField'),
        controller: _controller,
        focusNode: _focusNode,
        enabled: !_resolved,
        keyboardType: const TextInputType.numberWithOptions(
          signed: true,
          decimal: true,
        ),
        textInputAction: TextInputAction.done,
        autocorrect: false,
        enableSuggestions: false,
        scrollPadding: const EdgeInsets.only(bottom: 140),
        style: const TextStyle(fontSize: 20, color: GamePalette.textPrimary),
        decoration: const InputDecoration(
          labelText: answerFieldLabel,
          hintText: answerFieldHint,
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _checkTyped(),
        onChanged: (value) {
          // Once Cobus starts typing, the empty or unreadable
          // prompt has done its job; clear it so the screen
          // never says type an answer over a typed answer.
          if (_prompt != null && value.trim().isNotEmpty) {
            setState(() => _prompt = null);
          }
        },
      ),
      if (keys.isNotEmpty) ...[
        const SizedBox(height: 8),
        Row(
          children: [
            for (final key in keys)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: OutlinedButton(
                  onPressed: _resolved ? null : () => _insertKey(key),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(56, 48),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(key, style: const TextStyle(fontSize: 20)),
                ),
              ),
            Expanded(
              child: Text(
                keys.contains('r') ? remainderKeyCaption : ratioKeyCaption,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 16),
      GlowButton(
        onPressed: _resolved ? null : _checkTyped,
        child: const Text(checkButtonLabel),
      ),
      if (_prompt != null) ...[
        const SizedBox(height: 8),
        Text(
          _prompt!,
          style: const TextStyle(color: Color(0xFFFFB74D), fontSize: 16),
        ),
      ],
      if (!_resolved && _showExtraPrompt) ...[
        const SizedBox(height: 12),
        GameCard(
          key: _feedbackKey,
          accent: GamePalette.gold,
          child: Text(
            extraAttemptPrompt,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ] else if (!_resolved && _wrongAttempts == 1) ...[
        const SizedBox(height: 12),
        GameCard(
          key: _feedbackKey,
          accent: const Color(0xFFFFB74D),
          child: Text(
            retryPrompt,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    ];
  }

  Widget _buildHint(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(
          onPressed: () => setState(() => _showHint = !_showHint),
          child: Text(_showHint ? hideHintLabel : showHintLabel),
        ),
        if (_showHint)
          GameCard(
            child: Text(
              widget.exercise.hint,
              style: const TextStyle(
                color: GamePalette.textPrimary,
                fontSize: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFeedback(BuildContext context) {
    final item = widget.exercise;
    return GameCard(
      key: _feedbackKey,
      accent: _correct ? GamePalette.neonGreen : GamePalette.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _correct
                ? correctFeedback(item, showAnswer: widget.showAnswerInFeedback)
                : revealedFeedback(
                    item,
                    showAnswer: widget.showAnswerInFeedback,
                  ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final step in item.steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $step',
                style: const TextStyle(
                  color: GamePalette.textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
