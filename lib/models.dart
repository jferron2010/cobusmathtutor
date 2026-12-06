// Data models for the math tutor.
// All user facing text in this app avoids dashes, per the family rule.
// The minus sign in maths is the Unicode minus U+2212, never a hyphen.

/// The Unicode minus sign, used in questions and answers so a minus
/// is never written with a hyphen or a dash.
const String minus = '\u2212';

/// Format a number the way a student would write it: whole numbers
/// with no decimal point, other numbers with at most two decimals,
/// and a proper minus sign for negatives.
String fmtNum(double value) {
  final rounded = (value * 100).round() / 100;
  String text;
  if (rounded == rounded.truncateToDouble()) {
    text = rounded.truncate().toString();
  } else {
    text = rounded.toStringAsFixed(2);
    while (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
  }
  return text.replaceAll('-', minus);
}

/// Format a whole number with commas, the way a student would
/// write it, such as 45,210.
String fmtInt(int value) {
  final text = value.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) out.write(',');
    out.write(text[i]);
  }
  return value < 0 ? '-$out'.replaceAll('-', minus) : out.toString();
}

enum GradeLevel { five, six, seven }

extension GradeLevelLabel on GradeLevel {
  String get label {
    switch (this) {
      case GradeLevel.five:
        return 'Grade 5';
      case GradeLevel.six:
        return 'Grade 6';
      case GradeLevel.seven:
        return 'Grade 7';
    }
  }

  int get number {
    switch (this) {
      case GradeLevel.five:
        return 5;
      case GradeLevel.six:
        return 6;
      case GradeLevel.seven:
        return 7;
    }
  }
}

/// Ontario Mathematics 2020 strands used in this app.
enum Strand { number, algebra, data, spatial, financial }

extension StrandLabel on Strand {
  String get label {
    switch (this) {
      case Strand.number:
        return 'Number';
      case Strand.algebra:
        return 'Algebra';
      case Strand.data:
        return 'Data';
      case Strand.spatial:
        return 'Space and Shape';
      case Strand.financial:
        return 'Money';
    }
  }

  String get key {
    switch (this) {
      case Strand.number:
        return 'number';
      case Strand.algebra:
        return 'algebra';
      case Strand.data:
        return 'data';
      case Strand.spatial:
        return 'spatial';
      case Strand.financial:
        return 'financial';
    }
  }
}

enum ExerciseKind { drill, wordProblem }

/// How one question resolved: correct before the solution
/// showed, whether it was a retry comeback (wrong first
/// try, right on the retry), and whether a sprite skill
/// assisted the answer. A clean answer for skill points is
/// correct with no comeback and no skill assistance.
class QuestionOutcome {
  final bool correct;
  final bool comeback;
  final bool skillAssisted;

  const QuestionOutcome({
    required this.correct,
    required this.comeback,
    this.skillAssisted = false,
  });
}

class Profile {
  final String name;
  final GradeLevel grade;

  const Profile({required this.name, required this.grade});

  Profile copyWith({String? name, GradeLevel? grade}) {
    return Profile(name: name ?? this.name, grade: grade ?? this.grade);
  }
}

/// One maths lesson for a topic. The explanation is written in
/// plain words for a grade 5 to 7 student. The worked example is
/// not stored here: the lesson screen takes the first drill of the
/// topic, so the example steps always come from the same builders
/// as the drills and are always correct.
class Lesson {
  final GradeLevel grade;
  final Strand strand;
  final String topic;
  final String explanation;

  const Lesson({
    required this.grade,
    required this.strand,
    required this.topic,
    required this.explanation,
  });
}

/// One maths exercise. Computation topics take a typed answer;
/// fractions topics and conceptual topics keep four multiple
/// choice options. Word problems take a typed answer. Every
/// exercise carries a worked step by step solution, and the
/// last step states the answer.
class MathExercise {
  final String id;
  final GradeLevel grade;
  final Strand strand;
  final ExerciseKind kind;
  final String topic;
  final String question;
  final List<String> options;
  final String answer;
  final double answerValue;
  final List<String> steps;
  final String hint;

  const MathExercise({
    required this.id,
    required this.grade,
    required this.strand,
    required this.kind,
    required this.topic,
    required this.question,
    required this.options,
    required this.answer,
    required this.answerValue,
    required this.steps,
    required this.hint,
  });

  bool get isDrill => kind == ExerciseKind.drill;
}
