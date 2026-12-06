// Guided Walkthrough: step by step method guidance for a
// question topic, built from the lesson explanation and the
// worked example. The worked example final answer step is
// withheld, and the battle or practice question answer is
// masked wherever it would appear, so the walkthrough
// teaches the method without giving the answer away. The
// boy advances through the steps, then returns to answer
// the same question.
// All user facing text avoids dashes, per the family rule.

import 'package:flutter/material.dart';

import '../content/all.dart';
import '../content/lessons.dart';
import '../models.dart';
import '../theme/game_theme.dart';

const String walkthroughTitle = 'Guided Walkthrough';
const String walkthroughNextStep = 'Next step';
const String walkthroughBack = 'Back to the question';
const String walkthroughExampleLabel = 'Worked example';
const String walkthroughTryLabel = 'Now try your question with the same steps.';

String walkthroughStepCount(int current, int total) =>
    'Step $current of $total';

/// Mask every standalone appearance of the answer in [text].
String maskAnswer(String text, MathExercise question) {
  var out = text;
  final forms = <String>{
    question.answer,
    fmtNum(question.answerValue),
    question.answer.replaceAll(minus, '-'),
  };
  for (final form in forms) {
    if (form.isEmpty) continue;
    final pattern = RegExp('(?<![0-9])${RegExp.escape(form)}(?![0-9])');
    out = out.replaceAll(pattern, '?');
  }
  return out;
}

/// Build the walkthrough steps for [question]: the lesson
/// explanation, a worked example with its answer step
/// withheld, and a closing prompt. Topics without a lesson
/// (word problem stories) walk through the question method
/// steps with the answer masked.
List<String> buildWalkthroughSteps(MathExercise question) {
  final steps = <String>[];
  final lesson = lessonFor(question.grade, question.topic);
  if (lesson != null) {
    steps.add(lesson.explanation);
    final example = lessonExample(lesson);
    steps.add('$walkthroughExampleLabel: ${example.question}');
    final shown = example.steps.length > 1
        ? example.steps.take(example.steps.length - 1)
        : example.steps;
    steps.addAll(shown);
  } else {
    final shown = question.steps.length > 1
        ? question.steps.take(question.steps.length - 1)
        : question.steps;
    steps.addAll(shown);
  }
  steps.add(walkthroughTryLabel);
  return [for (final step in steps) maskAnswer(step, question)];
}

/// Open the walkthrough for [question]. Returns when the
/// boy taps back to the question.
Future<void> showWalkthroughDialog(
  BuildContext context,
  MathExercise question,
) {
  final steps = buildWalkthroughSteps(question);
  return showDialog<void>(
    context: context,
    builder: (context) =>
        _WalkthroughDialog(topic: question.topic, steps: steps),
  );
}

class _WalkthroughDialog extends StatefulWidget {
  final String topic;
  final List<String> steps;

  const _WalkthroughDialog({required this.topic, required this.steps});

  @override
  State<_WalkthroughDialog> createState() => _WalkthroughDialogState();
}

class _WalkthroughDialogState extends State<_WalkthroughDialog> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final last = _step >= widget.steps.length - 1;
    return AlertDialog(
      title: Text('$walkthroughTitle: ${widget.topic}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            walkthroughStepCount(_step + 1, widget.steps.length),
            style: const TextStyle(
              color: GamePalette.neonCyan,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          MeterBar(
            fraction: (_step + 1) / widget.steps.length,
            color: GamePalette.neonCyan,
          ),
          const SizedBox(height: 16),
          GameCard(
            child: Text(
              widget.steps[_step],
              style: const TextStyle(
                color: GamePalette.textPrimary,
                fontSize: 17,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (!last)
          GlowButton(
            onPressed: () => setState(() => _step++),
            child: const Text(walkthroughNextStep),
          )
        else
          GlowButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(walkthroughBack),
          ),
      ],
      actionsAlignment: MainAxisAlignment.center,
    );
  }
}

/// Every user facing string here, for the no dash test.
List<String> allWalkthroughStrings() {
  return [
    walkthroughTitle,
    walkthroughNextStep,
    walkthroughBack,
    walkthroughExampleLabel,
    walkthroughTryLabel,
    walkthroughStepCount(2, 5),
  ];
}
