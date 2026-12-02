// Builds an animated worked example for a lesson example
// exercise. The dispatcher picks the visual that fits the topic:
// column layout for addition, subtraction, multiplication and
// division, fraction bars for fractions, a number line for
// comparing and rounding and integers, dot groups for facts and
// probability, tiles for patterns and statistics, grids for area
// models, drawn diagrams for shapes and graphs, and working
// lines revealed one at a time for equations and money. Every
// builder reuses the same step text and the same answers as the
// drills, so the animation always matches the worked solution.
// When a question cannot be parsed, the builder falls back to
// revealing the text steps one at a time, so every topic still
// gets an animated player. All user facing text avoids dashes.
// v1.4.0 adds a second animated worked example on every lesson,
// built by buildSecondAnimation below. It teaches the same
// question type a different way, using a different method from
// the strategies Ontario schools commonly teach, so the two
// players together cover what Cobus is likely to meet in class.

import '../content/builders.dart';
import '../models.dart';
import 'frames.dart';

/// The animated worked example for a lesson example exercise.
AnimatedExample buildAnimation(MathExercise ex) {
  try {
    final built = _buildForTopic(ex);
    if (built != null && built.frames.isNotEmpty) return built;
  } catch (_) {
    // Fall through to the text step animation below.
  }
  return _linesAnimation(ex);
}

/// The second animated worked example for a lesson example
/// exercise: another way to solve the same question type, with a
/// different method from the first player. Falls back to the
/// text step animation when no second method fits, so every
/// lesson still gets a second player.
AnimatedExample buildSecondAnimation(MathExercise ex) {
  try {
    final built = _buildSecondForTopic(ex);
    if (built != null && built.frames.isNotEmpty) return built;
  } catch (_) {
    // Fall through to the text step animation below.
  }
  return _linesAnimation(ex);
}

/// Every caption used by the animations, for the no dash test.
/// Takes the lessons and the lesson example lookup from all.dart
/// so there is no dependency cycle.
List<String> allAnimationStrings(
  List<Lesson> lessons,
  MathExercise Function(Lesson) exampleFor,
) {
  final out = <String>[...playerStrings()];
  for (final lesson in lessons) {
    final ex = exampleFor(lesson);
    _addAnimationStrings(buildAnimation(ex), out);
    _addAnimationStrings(buildSecondAnimation(ex), out);
  }
  return out;
}

/// Every caption and visual label in one animation, added to
/// [out], for the no dash test.
void _addAnimationStrings(AnimatedExample anim, List<String> out) {
  for (final frame in anim.frames) {
    out.add(frame.caption);
    final v = frame.visual;
    if (v is ColumnVisual && v.note != null) out.add(v.note!);
    if (v is BarsVisual && v.resultLabel != null) {
      out.add(v.resultLabel!);
    }
    if (v is TilesVisual && v.runningTotal != null) {
      out.add(v.runningTotal!);
    }
    if (v is DotsVisual && v.countLabel != null) {
      out.add(v.countLabel!);
    }
    if (v is GridVisual) {
      if (v.colLabel != null) out.add(v.colLabel!);
      if (v.rowLabel != null) out.add(v.rowLabel!);
    }
    if (v is LinesVisual) out.addAll(v.lines);
    if (v is NumberLineVisual) {
      for (final p in v.points) {
        out.add(p.label);
      }
      if (v.arrowLabel != null) out.add(v.arrowLabel!);
    }
    if (v is ShapeVisual) {
      out.add(v.labelA);
      out.add(v.labelB);
      out.add(v.labelC);
      out.addAll(v.valueLabels);
    }
    if (v is BarsVisual) {
      for (final b in v.bars) {
        out.add(b.label);
      }
    }
    if (v is DotsVisual) {
      for (final g in v.groups) {
        out.add(g.label);
      }
    }
  }
}

// -----------------------------------------------------------------
// Parsing helpers
// -----------------------------------------------------------------

/// A plain number from question text: a hyphen or the Unicode
/// minus becomes a plain minus, commas are dropped.
double? _num(String raw) {
  final cleaned = raw.replaceAll(minus, '-').replaceAll(',', '');
  return double.tryParse(cleaned);
}

/// The two operands and the operator in a question shaped like
/// "What is 3456 + 2781?" or "What is 4.25 + 1.6?".
({double a, double b, String op})? _binary(String question) {
  final match = RegExp(
    r'What is ([−\-0-9.,]+) ([+−×÷]) ([−\-0-9.,]+)\?',
  ).firstMatch(question);
  if (match == null) return null;
  final a = _num(match.group(1)!);
  final b = _num(match.group(3)!);
  if (a == null || b == null) return null;
  return (a: a, b: b, op: match.group(2)!);
}

/// All fractions in a question, as (top, bottom) pairs.
List<(int, int)> _fractions(String question) {
  final out = <(int, int)>[];
  for (final m in RegExp(r'(\d+)/(\d+)').allMatches(question)) {
    out.add((int.parse(m.group(1)!), int.parse(m.group(2)!)));
  }
  return out;
}

/// All plain numbers in a question, in order.
List<double> _numbers(String question) {
  final out = <double>[];
  for (final m in RegExp(r'[−\-]?[0-9]+(\.[0-9]+)?').allMatches(question)) {
    final v = _num(m.group(0)!);
    if (v != null) out.add(v);
  }
  return out;
}

/// All numbers in a question, in order, keeping thousands
/// commas together, so 45,210 is one number, not two.
List<double> _commaNumbers(String question) {
  final out = <double>[];
  for (final m in RegExp(r'[−\-]?[0-9][0-9,]*(\.[0-9]+)?')
      .allMatches(question)) {
    final v = _num(m.group(0)!);
    if (v != null) out.add(v);
  }
  return out;
}

/// The sign in a question as an int: a minus gives a negative
/// number, a plus gives a positive one.
int _signed(String op, int value) => op == '−' ? -value : value;

/// The prime factors of a whole number, smallest first.
List<int> _primeFactors(int n) {
  final out = <int>[];
  var rest = n;
  var p = 2;
  while (p * p <= rest) {
    while (rest % p == 0) {
      out.add(p);
      rest ~/= p;
    }
    p++;
  }
  if (rest > 1) out.add(rest);
  return out;
}

/// True when [n] has a factor other than 1 and itself.
bool _isComposite(int n) {
  if (n < 4) return false;
  for (var i = 2; i * i <= n; i++) {
    if (n % i == 0) return true;
  }
  return false;
}

/// 10 to the power of [n].
int _pow10(int n) {
  var v = 1;
  for (var i = 0; i < n; i++) {
    v *= 10;
  }
  return v;
}

/// A row of cells from a plain string. [highlight] marks one
/// column index, or -1 for none. [carries] marks columns that
/// carry, shown with the carry style.
List<AnimCell> _cells(
  String row, {
  int highlight = -1,
  Set<int> carries = const {},
}) {
  return [
    for (var i = 0; i < row.length; i++)
      AnimCell(
        row[i],
        i == highlight
            ? CellStyle.highlight
            : carries.contains(i)
                ? CellStyle.carry
                : CellStyle.normal,
      ),
  ];
}

/// Right align [text] in a field of [width] characters.
String _pad(String text, int width) {
  return text.padLeft(width);
}

// -----------------------------------------------------------------
// Column arithmetic
// -----------------------------------------------------------------

/// Column addition or subtraction for whole numbers. Frames show
/// the stacked problem, then one column at a time from the right,
/// with the carry or borrow shown small above the next column.
/// Captions come from the exercise steps.
AnimatedExample _columnAddSub(MathExercise ex, String op) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  final answer = op == '+' ? a + b : a - b;
  final sa = a.toString();
  final sb = b.toString();
  final sans = answer.toString();
  final width = [sa.length, sb.length, sans.length].reduce(
        (x, y) => x > y ? x : y,
      ) +
      1;
  final top = _pad(sa, width);
  final bottom = _pad('$op$sb', width);
  final ansRow = _pad(sans, width);
  final ncols = [sa.length, sb.length].reduce((x, y) => x > y ? x : y);
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: ColumnVisual(
        rows: [_cells(top), _cells(bottom)],
        underlineAfter: 1,
      ),
    ),
  );
  // Per column state, from the right: the digit written in the
  // answer, and whether this column carries or borrows.
  final digits = <int>[];
  final carryOut = <bool>[];
  var carry = 0;
  for (var i = 0; i < ncols; i++) {
    final da = i < sa.length ? int.parse(sa[sa.length - 1 - i]) : 0;
    final db = i < sb.length ? int.parse(sb[sb.length - 1 - i]) : 0;
    if (op == '+') {
      final sum = da + db + carry;
      digits.add(sum % 10);
      carryOut.add(sum >= 10);
      carry = sum >= 10 ? 1 : 0;
    } else {
      var topDigit = da - carry;
      var borrowed = false;
      if (topDigit < db) {
        topDigit += 10;
        borrowed = true;
      }
      digits.add(topDigit - db);
      carryOut.add(borrowed);
      carry = borrowed ? 1 : 0;
    }
  }
  // The answer row revealed so far, as a string of the same width.
  String revealedAnswer(int worked) {
    final chars = List.filled(width, ' ');
    for (var i = 0; i < worked && i < digits.length; i++) {
      chars[width - 1 - i] = digits[i].toString();
    }
    // A final carry makes one more digit on the left.
    if (worked >= ncols && answer.toString().length > ncols) {
      chars[width - sans.length] = sans[0];
    }
    return chars.join();
  }

  // The carry row: a small 1 above the column that receives the
  // carry or borrow, for columns already worked.
  String carryRow(int worked) {
    final chars = List.filled(width, ' ');
    for (var i = 0; i < worked && i < carryOut.length; i++) {
      if (carryOut[i] && i + 1 < ncols) {
        chars[width - 1 - (i + 1)] = '1';
      }
    }
    return chars.join();
  }

  for (var col = 0; col < ncols; col++) {
    final caption = col + 1 < ex.steps.length
        ? ex.steps[col + 1]
        : ex.steps.last;
    final colIndex = width - 1 - col;
    final carryChars = carryRow(col + 1);
    final rows = <List<AnimCell>>[];
    if (carryChars.trim().isNotEmpty) {
      rows.add(_cells(carryChars, carries: {for (var i = 0; i < width; i++) if (carryChars[i] == '1') i}));
    }
    rows.add(_cells(top, highlight: colIndex));
    rows.add(_cells(bottom, highlight: colIndex));
    rows.add(_cells(revealedAnswer(col + 1), highlight: colIndex));
    frames.add(
      AnimFrame(
        caption: caption,
        visual: ColumnVisual(
          rows: rows,
          underlineAfter: rows.length - 2,
          highlightCol: colIndex,
        ),
      ),
    );
  }
  final finalCarry = carryRow(ncols);
  final finalRows = <List<AnimCell>>[
    if (finalCarry.trim().isNotEmpty)
      _cells(finalCarry, carries: {for (var i = 0; i < width; i++) if (finalCarry[i] == '1') i}),
    _cells(top),
    _cells(bottom),
    _cells(ansRow),
  ];
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: ColumnVisual(
        rows: finalRows,
        underlineAfter: finalRows.length - 2,
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// Column addition or subtraction for decimals. The decimal
/// points line up, and one place at a time is worked from the
/// right. Captions name the place being worked.
AnimatedExample _columnDecimal(MathExercise ex, String op) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final aText = _decimalText(parsed.a, ex.question, 0);
  final bText = _decimalText(parsed.b, ex.question, 1);
  if (aText == null || bText == null) return _linesAnimation(ex);
  final aParts = aText.split('.');
  final bParts = bText.split('.');
  final intDigits = aParts[0].length > bParts[0].length
      ? aParts[0].length
      : bParts[0].length;
  final fracDigits = (aParts.length > 1 ? aParts[1].length : 0) >
          (bParts.length > 1 ? bParts[1].length : 0)
      ? (aParts.length > 1 ? aParts[1].length : 0)
      : (bParts.length > 1 ? bParts[1].length : 0);
  String align(String text) {
    final parts = text.split('.');
    final whole = parts[0].padLeft(intDigits);
    final frac = (parts.length > 1 ? parts[1] : '').padRight(fracDigits, '0');
    return '$whole.$frac';
  }

  final top = align(aText);
  final bottom = '$op${align(bText)}';
  final width = top.length + 1;
  final topRow = _pad(top, width);
  final bottomRow = _pad(bottom, width);
  final answerValue = op == '+' ? parsed.a + parsed.b : parsed.a - parsed.b;
  final answerText = fmtNum(answerValue);
  final ansRow = _pad(align(answerText), width);
  // Places from the right, skipping the decimal point.
  final places = <String>[];
  for (var i = 0; i < fracDigits; i++) {
    places.add(i == 0 ? 'hundredths' : i == 1 ? 'tenths' : 'place');
  }
  const intPlaces = ['ones', 'tens', 'hundreds', 'thousands'];
  for (var i = 0; i < intDigits; i++) {
    places.add(intPlaces[i < intPlaces.length ? i : intPlaces.length - 1]);
  }
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: ColumnVisual(
        rows: [_cells(topRow), _cells(bottomRow)],
        underlineAfter: 1,
      ),
    ),
  );
  // String indices of the digit columns, from the right,
  // skipping the decimal point.
  final digitPositions = <int>[];
  for (var i = topRow.length - 1; i >= 0; i--) {
    if (topRow[i] != '.' && topRow[i] != ' ') {
      digitPositions.add(i);
    }
  }
  final total = digitPositions.length;
  var carry = 0;
  for (var col = 0; col < total; col++) {
    final pos = digitPositions[col];
    final place = places[col];
    final da = int.parse(topRow[pos]);
    final db = int.parse(bottomRow[pos]);
    late final String caption;
    if (op == '+') {
      final sum = da + db + carry;
      final carried = carry == 1 ? ' + 1 carried' : '';
      if (sum >= 10) {
        caption =
            'Add the $place: $da + $db$carried = $sum. Write ${sum % 10} and carry 1.';
      } else {
        caption = 'Add the $place: $da + $db$carried = $sum.';
      }
      carry = sum >= 10 ? 1 : 0;
    } else {
      var topDigit = da - carry;
      if (topDigit < db) {
        final shown = topDigit + 10;
        if (topDigit < 0) {
          caption =
              'The $place: $da already lent 1, so borrow 1 more from the next place. $shown $minus $db = ${shown - db}.';
        } else {
          caption =
              'The $place: $topDigit is less than $db, so borrow 1 from the next place. $shown $minus $db = ${shown - db}.';
        }
        carry = 1;
      } else {
        caption = 'The $place: $topDigit $minus $db = ${topDigit - db}.';
        carry = 0;
      }
    }
    final revealed = _revealDecimal(ansRow, total, col + 1, fracDigits);
    frames.add(
      AnimFrame(
        caption: caption,
        visual: ColumnVisual(
          rows: [
            _cells(topRow, highlight: pos),
            _cells(bottomRow, highlight: pos),
            _cells(revealed, highlight: pos),
          ],
          underlineAfter: 1,
          highlightCol: pos,
        ),
      ),
    );
  }
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: ColumnVisual(
        rows: [_cells(topRow), _cells(bottomRow), _cells(ansRow)],
        underlineAfter: 1,
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// The decimal text of an operand as written in the question,
/// so 1.6 stays 1.6 and does not become 1.60 before aligning.
String? _decimalText(double value, String question, int which) {
  final match = RegExp(r'[−\-]?[0-9]+(\.[0-9]+)?')
      .allMatches(question)
      .toList();
  if (which >= match.length) return null;
  return match[which].group(0)!.replaceAll(minus, '-');
}

/// Reveal the answer digits worked so far, counting digit
/// columns from the right and skipping the decimal point.
String _revealDecimal(String ansRow, int total, int worked, int fracDigits) {
  final chars = List.filled(ansRow.length, ' ');
  var digitIndex = 0;
  for (var i = ansRow.length - 1; i >= 0; i--) {
    if (ansRow[i] == '.') continue;
    if (digitIndex < worked) {
      chars[i] = ansRow[i];
    }
    digitIndex++;
  }
  return chars.join();
}

/// Column multiplication for a 2 digit number times a 1 or 2
/// digit number. Partial products appear one at a time under
/// the line, then the sum.
AnimatedExample _columnMult(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  final sa = a.toString();
  final sb = b.toString();
  final answer = a * b;
  final width = [sa.length, sb.length + 1, answer.toString().length]
          .reduce((x, y) => x > y ? x : y) +
      1;
  final top = _pad(sa, width);
  final bottom = _pad('×$sb', width);
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: 'Line the numbers up, ones under ones.',
      visual: ColumnVisual(
        rows: [_cells(top), _cells(bottom)],
        underlineAfter: 1,
      ),
    ),
  );
  if (b < 10) {
    // Split the 2 digit number into tens and ones.
    final tens = (a ~/ 10) * 10;
    final ones = a % 10;
    final part1 = tens * b;
    final part2 = ones * b;
    final rows = <List<AnimCell>>[
      _cells(top),
      _cells(bottom),
      _cells(_pad(part1.toString(), width)),
    ];
    frames.add(
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: ColumnVisual(rows: rows, underlineAfter: 1),
      ),
    );
    rows.add(_cells(_pad(part2.toString(), width)));
    frames.add(
      AnimFrame(
        caption: ex.steps.length > 2 ? ex.steps[2] : ex.steps.last,
        visual: ColumnVisual(rows: rows, underlineAfter: 1),
      ),
    );
    rows.add(_cells(_pad(answer.toString(), width)));
    frames.add(
      AnimFrame(
        caption: ex.steps.last,
        visual: ColumnVisual(
          rows: rows,
          underlineAfter: 1,
          underlineAfter2: rows.length - 2,
        ),
      ),
    );
  } else {
    final bOnes = b % 10;
    final bTens = (b ~/ 10) * 10;
    final part1 = a * bOnes;
    final part2 = a * bTens;
    final rows = <List<AnimCell>>[
      _cells(top),
      _cells(bottom),
      _cells(_pad(part1.toString(), width)),
    ];
    frames.add(
      AnimFrame(
        caption: ex.steps.isNotEmpty ? ex.steps[0] : ex.steps.last,
        visual: ColumnVisual(rows: rows, underlineAfter: 1),
      ),
    );
    rows.add(_cells(_pad(part2.toString(), width)));
    frames.add(
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: ColumnVisual(rows: rows, underlineAfter: 1),
      ),
    );
    rows.add(_cells(_pad(answer.toString(), width)));
    frames.add(
      AnimFrame(
        caption: ex.steps.last,
        visual: ColumnVisual(
          rows: rows,
          underlineAfter: 1,
          underlineAfter2: rows.length - 2,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// Column division by chunking: take away big multiples of the
/// divisor first, then the rest. Each chunk is one row under the
/// line, with a running count of how many times the divisor was
/// taken away.
AnimatedExample _columnDivChunk(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '÷') return _linesAnimation(ex);
  final dividend = parsed.a.toInt();
  final divisor = parsed.b.toInt();
  final chunks = <(int, int)>[];
  var left = dividend;
  var done = 0;
  if (left >= divisor * 10) {
    chunks.add((10, divisor * 10));
    left -= divisor * 10;
    done += 10;
  }
  final rest = left ~/ divisor;
  if (rest > 0) {
    chunks.add((rest, divisor * rest));
    left -= divisor * rest;
    done += rest;
  }
  final width = dividend.toString().length + 2;
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: 'Take away big chunks of $divisor.',
      visual: ColumnVisual(
        rows: [_cells(_pad(dividend.toString(), width))],
      ),
    ),
  );
  final rows = <List<AnimCell>>[_cells(_pad(dividend.toString(), width))];
  var taken = 0;
  for (var i = 0; i < chunks.length; i++) {
    taken += chunks[i].$1;
    // The running remainder after this chunk.
    var rem = dividend;
    for (var j = 0; j <= i; j++) {
      rem -= chunks[j].$2;
    }
    rows.add(_cells(_pad('−${chunks[i].$2}', width)));
    rows.add(_cells(_pad(rem.toString(), width)));
    frames.add(
      AnimFrame(
        caption: i < ex.steps.length ? ex.steps[i] : ex.steps.last,
        visual: ColumnVisual(
          rows: List.of(rows),
          underlineAfter: rows.length - 2,
          note: '$taken in all so far',
        ),
      ),
    );
  }
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: ColumnVisual(
        rows: List.of(rows),
        underlineAfter: rows.length - 2,
        note: '$done in all',
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// Column multiplication for a 3 or 4 digit number times a 2
/// or 3 digit number, the standard algorithm: one partial
/// product row per place of the second number, stacked under
/// the line, with the carries from each single digit
/// multiplication shown small above the top number. The last
/// frame adds the partial products.
AnimatedExample _columnMultBig(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  final sa = a.toString();
  final sb = b.toString();
  final answer = a * b;
  // Partial products, ones place first, skipping zero digits.
  final partials = <({int placeIndex, int digit, int value})>[];
  var rest = b;
  var place = 1;
  var placeIndex = 0;
  while (rest > 0) {
    final digit = rest % 10;
    if (digit != 0) {
      partials.add((placeIndex: placeIndex, digit: digit, value: a * digit * place));
    }
    rest ~/= 10;
    place *= 10;
    placeIndex++;
  }
  if (partials.isEmpty) return _linesAnimation(ex);
  final width = [
        sa.length,
        sb.length + 1,
        answer.toString().length,
        for (final p in partials) p.value.toString().length,
      ].reduce((x, y) => x > y ? x : y) +
      1;
  final top = _pad(sa, width);
  final bottom = _pad('×$sb', width);

  // The carry row for multiplying a by one digit: each carry
  // sits small above the column that receives it.
  String carryRowFor(int digit) {
    final chars = List.filled(width, ' ');
    var carryIn = 0;
    for (var i = 0; i < sa.length; i++) {
      final d = int.parse(sa[sa.length - 1 - i]);
      final carryOut = (d * digit + carryIn) ~/ 10;
      if (carryOut > 0 && i + 1 < sa.length) {
        chars[width - 1 - (i + 1)] = '$carryOut';
      }
      carryIn = carryOut;
    }
    return chars.join();
  }

  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: 'Line the numbers up, ones under ones.',
      visual: ColumnVisual(
        rows: [_cells(top), _cells(bottom)],
        underlineAfter: 1,
      ),
    ),
  );
  final partialRows = <List<AnimCell>>[];
  for (var k = 0; k < partials.length; k++) {
    final p = partials[k];
    partialRows.add(_cells(_pad(p.value.toString(), width)));
    final carryChars = carryRowFor(p.digit);
    final hasCarry = carryChars.trim().isNotEmpty;
    final rows = <List<AnimCell>>[
      if (hasCarry)
        _cells(
          carryChars,
          carries: {
            for (var i = 0; i < width; i++)
              if (carryChars[i] != ' ') i,
          },
        ),
      _cells(top),
      _cells(bottom, highlight: width - 1 - p.placeIndex),
      ...partialRows,
    ];
    frames.add(
      AnimFrame(
        caption: k < ex.steps.length ? ex.steps[k] : ex.steps.last,
        visual: ColumnVisual(
          rows: rows,
          underlineAfter: hasCarry ? 2 : 1,
        ),
      ),
    );
  }
  final finalRows = <List<AnimCell>>[
    _cells(top),
    _cells(bottom),
    ...partialRows,
    if (partials.length > 1) _cells(_pad(answer.toString(), width)),
  ];
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: ColumnVisual(
        rows: finalRows,
        underlineAfter: 1,
        underlineAfter2: partials.length > 1 ? finalRows.length - 2 : -1,
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// Column division by chunking with partial quotients sized
/// by place value: take away hundreds of the divisor first,
/// then tens, then ones. Each chunk is one row under the
/// line, with a running count of how many times the divisor
/// was taken away.
AnimatedExample _columnDivChunkBig(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '÷') return _linesAnimation(ex);
  final dividend = parsed.a.toInt();
  final divisor = parsed.b.toInt();
  if (divisor <= 0 || dividend <= 0) return _linesAnimation(ex);
  final chunks = <(int, int)>[];
  var left = dividend;
  var done = 0;
  while (left >= divisor) {
    final q = left ~/ divisor;
    var place = 1;
    var lead = q;
    while (lead >= 10) {
      lead ~/= 10;
      place *= 10;
    }
    final chunk = lead * place;
    chunks.add((chunk, chunk * divisor));
    left -= chunk * divisor;
    done += chunk;
  }
  if (chunks.isEmpty) return _linesAnimation(ex);
  final width = dividend.toString().length + 2;
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: 'Take away big chunks of $divisor.',
      visual: ColumnVisual(
        rows: [_cells(_pad(dividend.toString(), width))],
      ),
    ),
  );
  final rows = <List<AnimCell>>[_cells(_pad(dividend.toString(), width))];
  var taken = 0;
  var before = dividend;
  for (var i = 0; i < chunks.length; i++) {
    taken += chunks[i].$1;
    final after = before - chunks[i].$2;
    rows.add(_cells(_pad('−${chunks[i].$2}', width)));
    rows.add(_cells(_pad(after.toString(), width)));
    frames.add(
      AnimFrame(
        caption:
            '$divisor × ${chunks[i].$1} = ${chunks[i].$2}. Take that away: $before $minus ${chunks[i].$2} = $after.',
        visual: ColumnVisual(
          rows: List.of(rows),
          underlineAfter: rows.length - 2,
          note: '$taken in all so far',
        ),
      ),
    );
    before = after;
  }
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: ColumnVisual(
        rows: List.of(rows),
        underlineAfter: rows.length - 2,
        note: '$done in all',
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// Dot groups for multiplication and division facts. Groups
/// appear one at a time with a running count.
AnimatedExample _dotsFacts(MathExercise ex, bool multiply) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  final groups = multiply ? a : b;
  final perGroup = multiply ? b : a ~/ b;
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: DotsVisual(
        groups: const [],
        countLabel: multiply ? '$a groups of $b' : '$a shared into $b groups',
      ),
    ),
  );
  for (var g = 1; g <= groups; g++) {
    frames.add(
      AnimFrame(
        caption: g == groups ? ex.steps.last : 'Group $g: ${g * perGroup}.',
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < g; i++)
              DotsGroup(
                count: perGroup,
                shaded: i == g - 1 ? perGroup : 0,
                highlighted: i == g - 1,
                label: 'Group ${i + 1}',
              ),
          ],
          countLabel: '${g * perGroup} in all',
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.dots, answer: ex.answer);
}

/// Fraction bars for adding fractions. Each bar is split into
/// equal parts and the shaded parts are counted.
AnimatedExample _barsAddFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final n1 = fr[0].$1;
  final d1 = fr[0].$2;
  final n2 = fr[1].$1;
  final d2 = fr[1].$2;
  final frames = <AnimFrame>[];
  final sameBottom = d1 == d2;
  final common = sameBottom ? d1 : d1 * d2 ~/ gcd(d1, d2);
  final c1 = n1 * (common ~/ d1);
  final c2 = n2 * (common ~/ d2);
  final total = c1 + c2;
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: BarsVisual(
        bars: [BarSpec(segments: d1, shaded: n1, label: '$n1/$d1')],
      ),
    ),
  );
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: BarsVisual(
        bars: [
          BarSpec(segments: d1, shaded: n1, label: '$n1/$d1'),
          BarSpec(segments: d2, shaded: n2, label: '$n2/$d2'),
        ],
      ),
    ),
  );
  if (!sameBottom) {
    frames.add(
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(segments: common, shaded: c1, label: '$c1/$common'),
            BarSpec(segments: common, shaded: c2, label: '$c2/$common'),
          ],
        ),
      ),
    );
  }
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: BarsVisual(
        bars: [
          BarSpec(
            segments: common,
            shaded: total,
            label: '$total/$common',
            highlighted: true,
          ),
        ],
        resultLabel: ex.answer,
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.bars, answer: ex.answer);
}

/// Fraction bars for comparing two fractions. The greater bar
/// is highlighted at the end.
AnimatedExample _barsCompareFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final n1 = fr[0].$1;
  final d1 = fr[0].$2;
  final n2 = fr[1].$1;
  final d2 = fr[1].$2;
  final firstBigger = n1 * d2 > n2 * d1;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [BarSpec(segments: d1, shaded: n1, label: '$n1/$d1')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(segments: d1, shaded: n1, label: '$n1/$d1'),
            BarSpec(segments: d2, shaded: n2, label: '$n2/$d2'),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d1,
              shaded: n1,
              label: '$n1/$d1',
              highlighted: firstBigger,
            ),
            BarSpec(
              segments: d2,
              shaded: n2,
              label: '$n2/$d2',
              highlighted: !firstBigger,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// Fraction bars for equivalent fractions: the same bar split
/// into more parts.
AnimatedExample _barsEquivalentFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  // The multiplier comes from the first step, such as
  // "Multiply the top and the bottom by 2."
  var mult = 2;
  final m = RegExp(r'by (\d+)').firstMatch(ex.steps.first);
  if (m != null) mult = int.parse(m.group(1)!);
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [BarSpec(segments: d, shaded: n, label: '$n/$d')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d * mult,
              shaded: n * mult,
              label: '${n * mult}/${d * mult}',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d * mult,
              shaded: n * mult,
              label: '${n * mult}/${d * mult}',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// Bars for a fraction of a whole number or a fraction of a set:
/// the whole is split into equal parts and some are taken.
AnimatedExample _barsFractionOf(MathExercise ex) {
  final fr = _fractions(ex.question);
  final nums = _numbers(ex.question);
  if (fr.isEmpty || nums.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  // The total is the number that is not part of the fraction:
  // in "2/3 of 12" it is 12, in "24 counters, 1/3 are red"
  // it is 24.
  final total = nums
      .firstWhere((v) => v != n && v != d, orElse: () => nums.last)
      .toInt();
  final perPart = total ~/ d;
  final taken = perPart * n;
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: DotsVisual(
        groups: [
          for (var i = 0; i < d; i++)
            DotsGroup(count: perPart, label: 'Part ${i + 1}'),
        ],
        countLabel: '$total in all',
      ),
    ),
  );
  frames.add(
    AnimFrame(
      caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
      visual: DotsVisual(
        groups: [
          for (var i = 0; i < d; i++)
            DotsGroup(
              count: perPart,
              shaded: i < n ? perPart : 0,
              highlighted: i < n,
              label: 'Part ${i + 1}',
            ),
        ],
        countLabel: '$n of $d parts is $taken',
      ),
    ),
  );
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: DotsVisual(
        groups: [
          for (var i = 0; i < d; i++)
            DotsGroup(
              count: perPart,
              shaded: i < n ? perPart : 0,
              highlighted: i < n,
              label: 'Part ${i + 1}',
            ),
        ],
        countLabel: ex.answer,
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.dots, answer: ex.answer);
}

/// Bars for dividing a whole number by a unit fraction: each
/// whole is split into parts and the parts are counted.
AnimatedExample _barsDivideByFraction(MathExercise ex) {
  final fr = _fractions(ex.question);
  final nums = _numbers(ex.question);
  if (fr.isEmpty || nums.isEmpty) return _linesAnimation(ex);
  final d = fr[0].$2;
  final whole = nums.first.toInt();
  final total = whole * d;
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: BarsVisual(
        bars: [
          for (var i = 0; i < whole; i++)
            BarSpec(segments: d, shaded: 0, label: 'Whole ${i + 1}'),
        ],
      ),
    ),
  );
  var counted = 0;
  for (var i = 0; i < whole; i++) {
    counted += d;
    frames.add(
      AnimFrame(
        caption: i == whole - 1
            ? ex.steps.last
            : 'Each whole has $d parts. Counted $counted so far.',
        visual: BarsVisual(
          bars: [
            for (var j = 0; j < whole; j++)
              BarSpec(
                segments: d,
                shaded: j <= i ? d : 0,
                label: 'Whole ${j + 1}',
                highlighted: j == i,
              ),
          ],
          resultLabel: counted == total ? ex.answer : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.bars, answer: ex.answer);
}

/// A whole number times a fraction: that many bars, each shaded
/// to the fraction, then combined.
AnimatedExample _barsWholeTimesFraction(MathExercise ex) {
  final fr = _fractions(ex.question);
  final nums = _numbers(ex.question);
  if (fr.isEmpty || nums.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  final whole = nums.first.toInt();
  final totalTop = whole * n;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            for (var i = 0; i < whole; i++)
              BarSpec(segments: d, shaded: n, label: '$n/$d'),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d,
              shaded: totalTop > d ? d : totalTop,
              label: totalTop > d ? '$d/$d' : '$totalTop/$d',
            ),
            if (totalTop > d)
              BarSpec(
                segments: d,
                shaded: totalTop - d,
                label: '${totalTop - d}/$d',
              ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d,
              shaded: totalTop > d ? d : totalTop,
              label: totalTop > d ? '$d/$d' : '$totalTop/$d',
              highlighted: true,
            ),
            if (totalTop > d)
              BarSpec(
                segments: d,
                shaded: totalTop - d,
                label: '${totalTop - d}/$d',
                highlighted: true,
              ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// An area model grid for multiplying two fractions: shade
/// columns for the first fraction, rows for the second, and the
/// overlap is the answer.
AnimatedExample _gridMultiplyFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final n1 = fr[0].$1;
  final d1 = fr[0].$2;
  final n2 = fr[1].$1;
  final d2 = fr[1].$2;
  GridCellState cell(int r, int c, int stage) {
    final inCol = c < n1;
    final inRow = r < n2;
    if (stage == 0) return inCol ? GridCellState.col : GridCellState.empty;
    if (stage == 1) {
      if (inCol && inRow) return GridCellState.both;
      if (inCol) return GridCellState.col;
      if (inRow) return GridCellState.row;
      return GridCellState.empty;
    }
    if (inCol && inRow) return GridCellState.highlight;
    return GridCellState.dim;
  }

  List<List<GridCellState>> grid(int stage) {
    return [
      for (var r = 0; r < d2; r++)
        [for (var c = 0; c < d1; c++) cell(r, c, stage)],
    ];
  }

  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: GridVisual(
          rows: d2,
          cols: d1,
          cells: grid(0),
          colLabel: 'Shade $n1 of $d1 columns',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: GridVisual(
          rows: d2,
          cols: d1,
          cells: grid(1),
          colLabel: 'Shade $n1 of $d1 columns',
          rowLabel: 'Shade $n2 of $d2 rows',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: GridVisual(
          rows: d2,
          cols: d1,
          cells: grid(2),
          colLabel: 'The overlap is ${n1 * n2} of ${d1 * d2} squares',
        ),
      ),
    ],
    kind: AnimKind.grid,
    answer: ex.answer,
  );
}

/// Dividing fractions: flip the second fraction and multiply,
/// shown with bars.
AnimatedExample _barsDivideFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final n1 = fr[0].$1;
  final d1 = fr[0].$2;
  final n2 = fr[1].$1;
  final d2 = fr[1].$2;
  final top = n1 * d2;
  final bottom = d1 * n2;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(segments: d1, shaded: n1, label: '$n1/$d1'),
            BarSpec(segments: d2, shaded: n2, label: '$n2/$d2'),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.first,
        visual: LinesVisual(
          lines: [
            '$n1/$d1 ÷ $n2/$d2',
            'Flip $n2/$d2 to $d2/$n2',
          ],
          highlightLine: 1,
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: bottom,
              shaded: top > bottom ? bottom : top,
              label: top > bottom ? '$bottom/$bottom' : '$top/$bottom',
            ),
            if (top > bottom)
              BarSpec(
                segments: bottom,
                shaded: top - bottom,
                label: '${top - bottom}/$bottom',
              ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: bottom,
              shaded: top > bottom ? bottom : top,
              label: top > bottom ? '$bottom/$bottom' : '$top/$bottom',
              highlighted: true,
            ),
            if (top > bottom)
              BarSpec(
                segments: bottom,
                shaded: top - bottom,
                label: '${top - bottom}/$bottom',
                highlighted: true,
              ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// A number line comparing several values. Points appear one
/// at a time, then the picked value is highlighted.
AnimatedExample _lineCompare(
  MathExercise ex, {
  required List<double> values,
  required List<String> labels,
  required int pick,
}) {
  final min = values.reduce((a, b) => a < b ? a : b);
  final max = values.reduce((a, b) => a > b ? a : b);
  final span = (max - min).abs();
  final pad = span == 0 ? 1.0 : span * 0.15 + 0.01;
  final frames = <AnimFrame>[];
  for (var i = 0; i < values.length; i++) {
    frames.add(
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: min - pad,
          max: max + pad,
          points: [
            for (var j = 0; j <= i; j++)
              LinePoint(value: values[j], label: labels[j]),
          ],
        ),
      ),
    );
  }
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: NumberLineVisual(
        min: min - pad,
        max: max + pad,
        points: [
          for (var j = 0; j < values.length; j++)
            LinePoint(
              value: values[j],
              label: labels[j],
              highlighted: j == pick,
              dim: j != pick,
            ),
        ],
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// A number line for rounding: the value is marked, then an
/// arrow jumps to the rounded value.
AnimatedExample _lineRound(MathExercise ex, double value, double rounded) {
  final lo = value < rounded ? value : rounded;
  final hi = value > rounded ? value : rounded;
  final pad = ((hi - lo).abs()) * 0.4 + 0.05;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: [LinePoint(value: value, label: fmtNum(value))],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: [
            LinePoint(value: value, label: fmtNum(value)),
            LinePoint(value: rounded, label: fmtNum(rounded), highlighted: true),
          ],
          arrowFrom: value,
          arrowTo: rounded,
          arrowLabel: 'Rounds to ${fmtNum(rounded)}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: [
            LinePoint(value: value, label: fmtNum(value), dim: true),
            LinePoint(value: rounded, label: fmtNum(rounded), highlighted: true),
          ],
          arrowFrom: value,
          arrowTo: rounded,
          arrowLabel: 'Rounds to ${fmtNum(rounded)}',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// A number line for adding or subtracting integers: start at
/// one number and jump by the other.
AnimatedExample _lineIntegerMove(MathExercise ex, double start, double delta) {
  final end = start + delta;
  final lo = [start, end, 0.0].reduce((a, b) => a < b ? a : b);
  final hi = [start, end, 0.0].reduce((a, b) => a > b ? a : b);
  final pad = ((hi - lo).abs()) * 0.2 + 1;
  final direction = delta >= 0 ? 'right' : 'left';
  final steps = delta.abs().toInt();
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: [LinePoint(value: start, label: fmtNum(start))],
        ),
      ),
      AnimFrame(
        caption: 'Move $steps steps to the $direction.',
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: [
            LinePoint(value: start, label: fmtNum(start), dim: true),
            LinePoint(value: end, label: fmtNum(end), highlighted: true),
          ],
          arrowFrom: start,
          arrowTo: end,
          arrowLabel: '${delta >= 0 ? '+' : ''}${fmtNum(delta)}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: [
            LinePoint(value: start, label: fmtNum(start), dim: true),
            LinePoint(value: end, label: fmtNum(end), highlighted: true),
          ],
          arrowFrom: start,
          arrowTo: end,
          arrowLabel: '${delta >= 0 ? '+' : ''}${fmtNum(delta)}',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Digit tiles for place value: the number is shown as tiles
/// and the digit in question is highlighted.
AnimatedExample _tilesPlaceValue(
  MathExercise ex,
  String number,
  int digitIndex,
  String placeName,
) {
  final digits = number.replaceAll(',', '').split('');
  final tiles = [
    for (var i = 0; i < digits.length; i++)
      TileSpec(digits[i], i == digitIndex ? TileState.highlight : TileState.normal),
  ];
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(
          rows: [
            [for (var i = 0; i < digits.length; i++) TileSpec(digits[i])],
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: TilesVisual(rows: [tiles]),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [tiles],
          runningTotal: 'The $placeName digit is worth ${ex.answer}',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Number tiles for patterns, means, medians, factors and
/// divisibility. The tiles appear one at a time, then the
/// answer tile is highlighted.
AnimatedExample _tilesSequence(
  MathExercise ex, {
  required List<String> tiles,
  required int highlight,
  String? runningTotal,
}) {
  final frames = <AnimFrame>[];
  for (var i = 0; i < tiles.length; i++) {
    frames.add(
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(
          rows: [
            [for (var j = 0; j <= i; j++) TileSpec(tiles[j])],
          ],
        ),
      ),
    );
  }
  frames.add(
    AnimFrame(
      caption: ex.steps.last,
      visual: TilesVisual(
        rows: [
          [
            for (var j = 0; j < tiles.length; j++)
              TileSpec(
                tiles[j],
                highlight < 0
                    ? TileState.normal
                    : j == highlight
                        ? TileState.highlight
                        : TileState.dim,
              ),
          ],
        ],
        runningTotal: runningTotal,
      ),
    ),
  );
  return AnimatedExample(frames: frames, kind: AnimKind.tiles, answer: ex.answer);
}

/// A probability bag: dots for the marbles, some coloured, with
/// the count shown as a fraction.
AnimatedExample _dotsProbability(
  MathExercise ex, {
  required int good,
  required int total,
  required String goodLabel,
}) {
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: DotsVisual(
          groups: [DotsGroup(count: total, shaded: 0, label: '$total in all')],
          countLabel: '$total in all',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: DotsVisual(
          groups: [
            DotsGroup(
              count: total,
              shaded: good,
              highlighted: true,
              label: '$good $goodLabel',
            ),
          ],
          countLabel: '$good out of $total',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: DotsVisual(
          groups: [
            DotsGroup(
              count: total,
              shaded: good,
              highlighted: true,
              label: '$good $goodLabel',
            ),
          ],
          countLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.dots,
    answer: ex.answer,
  );
}

/// A percent bar: a bar split into ten or four parts with the
/// percent shaded, then the amount it stands for.
AnimatedExample _barsPercent(MathExercise ex, int percent, double total) {
  final segments = percent % 10 == 0 ? 10 : 4;
  final shaded = (percent * segments / 100).round();
  final amount = total * percent / 100;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [BarSpec(segments: segments, shaded: 0, label: '$total')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: segments,
              shaded: shaded,
              label: '$percent% is ${fmtNum(amount)}',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: segments,
              shaded: shaded,
              label: '$percent% is ${fmtNum(amount)}',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// The fallback and the home of equations and money: the worked
/// steps appear one line at a time, the newest line highlighted,
/// like writing on paper.
AnimatedExample _linesAnimation(MathExercise ex) {
  final frames = <AnimFrame>[];
  for (var i = 0; i < ex.steps.length; i++) {
    frames.add(
      AnimFrame(
        caption: ex.steps[i],
        visual: LinesVisual(
          lines: ex.steps.sublist(0, i + 1),
          highlightLine: i,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.lines, answer: ex.answer);
}

/// Tile stages, for factor trees and multi row lists: each stage
/// is one row of tiles.
AnimatedExample _tilesStages(
  MathExercise ex,
  List<List<String>> stages, {
  int highlightStage = -1,
  String? runningTotal,
}) {
  final frames = <AnimFrame>[];
  for (var i = 0; i < stages.length; i++) {
    frames.add(
      AnimFrame(
        caption: i < ex.steps.length ? ex.steps[i] : ex.steps.last,
        visual: TilesVisual(
          rows: [
            [
              for (final t in stages[i])
                TileSpec(
                  t,
                  i == highlightStage && t == ex.answer
                      ? TileState.highlight
                      : TileState.normal,
                ),
            ],
          ],
          runningTotal: i == stages.length - 1 ? runningTotal : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.tiles, answer: ex.answer);
}

/// One fraction bar with some parts shaded.
AnimatedExample _barsOnePart(MathExercise ex, int n, int d) {
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [BarSpec(segments: d, shaded: 0, label: '$d parts')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d,
              shaded: n,
              label: '$n/$d',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d,
              shaded: n,
              label: '$n/$d',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// A ratio shown as parts of one bar: the first part shaded one
/// colour, the second part another.
AnimatedExample _barsRatio(MathExercise ex, int a, int b, int mult) {
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: a + b,
              shaded: a,
              secondShaded: b,
              label: '$a:$b',
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: (a + b) * mult,
              shaded: a * mult,
              secondShaded: b * mult,
              label: '${a * mult}:${b * mult}',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: (a + b) * mult,
              shaded: a * mult,
              secondShaded: b * mult,
              label: '${a * mult}:${b * mult}',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// A ratio word problem: 3 parts is 15, so 1 part is 5, and
/// 5 parts is 25. The bar shows the parts.
AnimatedExample _barsRatioParts(MathExercise ex, int a, int b) {
  final nums = _numbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final known = nums.last.toInt();
  final onePart = known ~/ a;
  final other = onePart * b;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: a + b,
              shaded: a,
              secondShaded: b,
              label: '$a parts and $b parts',
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: a + b,
              shaded: a,
              secondShaded: b,
              label: '$a parts is $known',
              highlighted: true,
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: a + b,
              shaded: a,
              secondShaded: b,
              label: '1 part is $onePart, so $b parts is $other',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: a + b,
              shaded: a,
              secondShaded: b,
              label: '$b parts is $other',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// A grid filled one row at a time, for area of a rectangle.
AnimatedExample _gridArea(MathExercise ex, int length, int width) {
  final frames = <AnimFrame>[];
  for (var r = 0; r <= width; r++) {
    final cells = [
      for (var row = 0; row < width; row++)
        [
          for (var col = 0; col < length; col++)
            row < r ? GridCellState.highlight : GridCellState.empty,
        ],
    ];
    frames.add(
      AnimFrame(
        caption: r == 0
            ? ex.steps.first
            : r == width
                ? ex.steps.last
                : 'Row ${r + 1}: ${length * r} squares so far.',
        visual: GridVisual(
          rows: width,
          cols: length,
          cells: cells,
          colLabel: '$length cm long',
          rowLabel: '$width cm wide',
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.grid, answer: ex.answer);
}

/// A square grid for exponents: 9 rows of 9 is 81.
AnimatedExample _gridExponent(MathExercise ex, int base) {
  final frames = <AnimFrame>[];
  for (var r = 0; r <= base; r += 3) {
    final shown = r > base ? base : r;
    final cells = [
      for (var row = 0; row < base; row++)
        [
          for (var col = 0; col < base; col++)
            row < shown ? GridCellState.highlight : GridCellState.empty,
        ],
    ];
    frames.add(
      AnimFrame(
        caption: shown == 0
            ? ex.steps.first
            : shown == base
                ? ex.steps.last
                : '$shown rows of $base is ${shown * base}.',
        visual: GridVisual(
          rows: base,
          cols: base,
          cells: cells,
          colLabel: '$base rows of $base',
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.grid, answer: ex.answer);
}

/// Column multiplication for a decimal times a whole number:
/// multiply as whole numbers, then put the decimal point back.
AnimatedExample _columnMultDecimal(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final aText = _decimalText(parsed.a, ex.question, 0);
  final bText = _decimalText(parsed.b, ex.question, 1);
  if (aText == null || bText == null) return _linesAnimation(ex);
  final aInt = int.parse(aText.replaceAll('.', ''));
  final bInt = int.parse(bText.replaceAll('.', ''));
  final product = aInt * bInt;
  final width = [aText.length, bText.length + 1, product.toString().length]
          .reduce((x, y) => x > y ? x : y) +
      1;
  final top = _pad(aText, width);
  final bottom = _pad('×$bText', width);
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: ColumnVisual(
          rows: [_cells(top), _cells(bottom)],
          underlineAfter: 1,
        ),
      ),
      AnimFrame(
        caption: ex.steps.first,
        visual: ColumnVisual(
          rows: [
            _cells(top),
            _cells(bottom),
            _cells(_pad(product.toString(), width)),
          ],
          underlineAfter: 1,
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: ColumnVisual(
          rows: [
            _cells(top),
            _cells(bottom),
            _cells(_pad(fmtNum(ex.answerValue), width)),
          ],
          underlineAfter: 1,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: ColumnVisual(
          rows: [
            _cells(top),
            _cells(bottom),
            _cells(_pad(fmtNum(ex.answerValue), width)),
          ],
          underlineAfter: 1,
        ),
      ),
    ],
    kind: AnimKind.column,
    answer: ex.answer,
  );
}

/// Multiplying an integer by a whole number on a number line:
/// jumps of the same size, all in the negative direction.
AnimatedExample _lineMultInteger(MathExercise ex, int a, int b) {
  final end = a * b;
  final lo = end < 0 ? end : 0;
  final hi = end > 0 ? end : 0;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: lo - 2,
          max: hi + 2,
          points: [const LinePoint(value: 0, label: '0')],
        ),
      ),
      AnimFrame(
        caption: '$b jumps of $a.',
        visual: NumberLineVisual(
          min: lo - 2,
          max: hi + 2,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: end.toDouble(), label: fmtNum(end.toDouble()), highlighted: true),
          ],
          arrowFrom: 0,
          arrowTo: end.toDouble(),
          arrowLabel: '$b jumps of $a',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: lo - 2,
          max: hi + 2,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: end.toDouble(), label: fmtNum(end.toDouble()), highlighted: true),
          ],
          arrowFrom: 0,
          arrowTo: end.toDouble(),
          arrowLabel: '$b jumps of $a',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Dividing an integer on a number line: split the distance
/// into equal jumps.
AnimatedExample _lineDivInteger(MathExercise ex, int a, int b) {
  final q = a ~/ b;
  final lo = a < 0 ? a : 0;
  final hi = a > 0 ? a : 0;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: lo - 2,
          max: hi + 2,
          points: [LinePoint(value: a.toDouble(), label: fmtNum(a.toDouble()))],
        ),
      ),
      AnimFrame(
        caption: '$a shared into $b equal jumps.',
        visual: NumberLineVisual(
          min: lo - 2,
          max: hi + 2,
          points: [
            LinePoint(value: a.toDouble(), label: fmtNum(a.toDouble()), dim: true),
            LinePoint(value: q.toDouble(), label: fmtNum(q.toDouble()), highlighted: true),
          ],
          arrowFrom: a.toDouble(),
          arrowTo: 0,
          arrowLabel: '$b jumps of $q',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: lo - 2,
          max: hi + 2,
          points: [
            LinePoint(value: a.toDouble(), label: fmtNum(a.toDouble()), dim: true),
            LinePoint(value: q.toDouble(), label: fmtNum(q.toDouble()), highlighted: true),
          ],
          arrowFrom: a.toDouble(),
          arrowTo: 0,
          arrowLabel: '$b jumps of $q',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Two independent events: the chance of each, then multiply.
AnimatedExample _dotsTwoEvents(MathExercise ex, int d1, int d2) {
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: DotsVisual(
          groups: [
            DotsGroup(count: d1, shaded: 1, label: '1 out of $d1'),
          ],
          countLabel: 'Chance 1/$d1',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: DotsVisual(
          groups: [
            DotsGroup(count: d1, shaded: 1, label: '1 out of $d1'),
            DotsGroup(count: d2, shaded: 1, label: '1 out of $d2'),
          ],
          countLabel: 'Chance 1/$d2',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: LinesVisual(
          lines: [
            '1/$d1 × 1/$d2',
            '1/${d1 * d2}',
          ],
          highlightLine: 1,
        ),
      ),
    ],
    kind: AnimKind.dots,
    answer: ex.answer,
  );
}

/// Two draws without replacement: the bag changes after the
/// first draw.
AnimatedExample _dotsDependent(MathExercise ex, int red, int blue) {
  final total = red + blue;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: DotsVisual(
          groups: [
            DotsGroup(count: total, shaded: red, label: '$red red, $blue blue'),
          ],
          countLabel: '$red out of $total',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: DotsVisual(
          groups: [
            DotsGroup(count: total - 1, shaded: red - 1, label: '${red - 1} red left'),
          ],
          countLabel: '${red - 1} out of ${total - 1} left',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: LinesVisual(
          lines: [
            '$red/$total × ${red - 1}/${total - 1}',
            ex.answer,
          ],
          highlightLine: 1,
        ),
      ),
    ],
    kind: AnimKind.dots,
    answer: ex.answer,
  );
}

/// Percent increase shown as a bar that grows by one quarter.
AnimatedExample _barsPercentIncrease(MathExercise ex, double base, int percent) {
  final increase = base * percent / 100;
  final total = base + increase;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(segments: 4, shaded: 4, label: fmtNum(base)),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: 5,
              shaded: 5,
              label: '${fmtNum(base)} + ${fmtNum(increase)}',
              highlighted: true,
            ),
          ],
          resultLabel: fmtNum(total),
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: 5,
              shaded: 5,
              label: fmtNum(total),
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// Drawn diagrams for shapes, coordinate grids and graphs.
/// Each topic parses its dimensions from the question.
AnimatedExample? _shapeAnimation(MathExercise ex) {
  final nums = _numbers(ex.question);
  switch (ex.topic) {
    case 'Angles in a triangle':
      if (nums.length < 2) return null;
      final a1 = nums[0];
      final a2 = nums[1];
      final a3 = 180 - a1 - a2;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'triangle', a: a1, b: a2, c: a3, stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'triangle', a: a1, b: a2, c: a3, stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'triangle', a: a1, b: a2, c: a3, stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Perimeter':
      if (nums.length < 2) return null;
      final length = nums[0];
      final width = nums[1];
      final sides = [length, width, length, width];
      final frames = <AnimFrame>[];
      for (var s = 0; s <= 4; s++) {
        final total = sides.take(s).fold(0.0, (a, b) => a + b);
        frames.add(
          AnimFrame(
            caption: s == 0
                ? ex.steps.first
                : s == 4
                    ? ex.steps.last
                    : 'Side ${s + 1}: ${fmtNum(sides[s - 1])}. Running total ${fmtNum(total)}.',
            visual: ShapeVisual(
              kind: 'rectangle',
              a: length,
              b: width,
              highlight: s - 1,
              stage: s,
            ),
          ),
        );
      }
      return AnimatedExample(frames: frames, kind: AnimKind.shape, answer: ex.answer);
    case 'Coordinate grid':
      final m = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)').firstMatch(ex.question);
      if (m == null) return null;
      final x = _num(m.group(1)!)!;
      final y = _num(m.group(2)!)!;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'coord', px: x, py: y, stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'coord', px: x, py: y, stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'coord', px: x, py: y, stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Slides, flips, and turns':
    case 'Transformations':
      final m = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)').firstMatch(ex.question);
      if (m == null) return null;
      final x = _num(m.group(1)!)!;
      final y = _num(m.group(2)!)!;
      final target = _targetPoint(ex);
      if (target == null) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'coord', px: x, py: y, qx: target.$1, qy: target.$2, stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'coord', px: x, py: y, qx: target.$1, qy: target.$2, stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'coord', px: x, py: y, qx: target.$1, qy: target.$2, stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Coordinate grid in four quadrants':
    case 'Transformations on a coordinate grid':
      final m = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)').firstMatch(ex.question);
      if (m == null) return null;
      final x = _num(m.group(1)!)!;
      final y = _num(m.group(2)!)!;
      final target = _targetPoint(ex);
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(
              kind: 'coord4',
              px: x,
              py: y,
              qx: target?.$1 ?? 0,
              qy: target?.$2 ?? 0,
              stage: 0,
            ),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(
              kind: 'coord4',
              px: x,
              py: y,
              qx: target?.$1 ?? 0,
              qy: target?.$2 ?? 0,
              stage: 1,
            ),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(
              kind: 'coord4',
              px: x,
              py: y,
              qx: target?.$1 ?? 0,
              qy: target?.$2 ?? 0,
              stage: 2,
            ),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Area of a parallelogram':
      if (nums.length < 2) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'parallelogram', a: nums[0], b: nums[1], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'parallelogram', a: nums[0], b: nums[1], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'parallelogram', a: nums[0], b: nums[1], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Area of a trapezoid':
      if (nums.length < 3) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'trapezoid', a: nums[0], b: nums[1], c: nums[2], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'trapezoid', a: nums[0], b: nums[1], c: nums[2], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'trapezoid', a: nums[0], b: nums[1], c: nums[2], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Surface area of a rectangular prism':
      if (nums.length < 3) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'net', a: nums[0], b: nums[1], c: nums[2], stage: 0),
          ),
          for (var i = 1; i < ex.steps.length; i++)
            AnimFrame(
              caption: ex.steps[i],
              visual: ShapeVisual(kind: 'net', a: nums[0], b: nums[1], c: nums[2], stage: i),
            ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Volume of a rectangular prism':
      if (nums.length < 3) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'box', a: nums[0], b: nums[1], c: nums[2], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'box', a: nums[0], b: nums[1], c: nums[2], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'box', a: nums[0], b: nums[1], c: nums[2], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Complementary and supplementary angles':
      if (nums.isEmpty) return null;
      final known = nums[0];
      final total = ex.question.contains('complementary') ? 90.0 : 180.0;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'angle', a: known, b: total, stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'angle', a: known, b: total, stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'angle', a: known, b: total, stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Quadrilaterals':
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'square', stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'square', stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'square', stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Area of a circle':
      if (nums.isEmpty) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'circle', a: nums[0], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'circle', a: nums[0], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'circle', a: nums[0], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Circumference of a circle':
      if (nums.isEmpty) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'circleD', a: nums[0], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'circleD', a: nums[0], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'circleD', a: nums[0], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Volume of a cylinder':
      if (nums.length < 2) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'cylinder', a: nums[0], b: nums[1], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'cylinder', a: nums[0], b: nums[1], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'cylinder', a: nums[0], b: nums[1], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Surface area of a cylinder':
      if (nums.length < 2) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'cylinderNet', a: nums[0], b: nums[1], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'cylinderNet', a: nums[0], b: nums[1], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[2] : ex.steps.last,
            visual: ShapeVisual(kind: 'cylinderNet', a: nums[0], b: nums[1], stage: 2),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'cylinderNet', a: nums[0], b: nums[1], stage: 3),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Scale and dilations':
      if (nums.length < 2) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(kind: 'scale', a: nums[0], b: nums[1], stage: 0),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(kind: 'scale', a: nums[0], b: nums[1], stage: 1),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(kind: 'scale', a: nums[0], b: nums[1], stage: 2),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Reading a bar graph':
      final values = _barGraphValues(ex.question);
      if (values == null) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(
              kind: 'barChart',
              values: values.$1,
              valueLabels: values.$2,
              stage: 0,
            ),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(
              kind: 'barChart',
              values: values.$1,
              valueLabels: values.$2,
              highlight: values.$3,
              stage: 1,
            ),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(
              kind: 'barChart',
              values: values.$1,
              valueLabels: values.$2,
              highlight: values.$3,
              stage: 2,
            ),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Reading a broken line graph':
      final values = _lineGraphValues(ex.question);
      if (values == null) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(
              kind: 'lineChart',
              values: values.$1,
              valueLabels: values.$2,
              stage: 0,
            ),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(
              kind: 'lineChart',
              values: values.$1,
              valueLabels: values.$2,
              highlight: values.$3,
              stage: 1,
            ),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(
              kind: 'lineChart',
              values: values.$1,
              valueLabels: values.$2,
              highlight: values.$3,
              stage: 2,
            ),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    case 'Reading a circle graph':
      final values = _pieValues(ex.question);
      if (values == null) return null;
      return AnimatedExample(
        frames: [
          AnimFrame(
            caption: ex.steps.first,
            visual: ShapeVisual(
              kind: 'pie',
              values: values.$1,
              valueLabels: values.$2,
              stage: 0,
            ),
          ),
          AnimFrame(
            caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
            visual: ShapeVisual(
              kind: 'pie',
              values: values.$1,
              valueLabels: values.$2,
              highlight: values.$3,
              stage: 1,
            ),
          ),
          AnimFrame(
            caption: ex.steps.last,
            visual: ShapeVisual(
              kind: 'pie',
              values: values.$1,
              valueLabels: values.$2,
              highlight: values.$3,
              stage: 2,
            ),
          ),
        ],
        kind: AnimKind.shape,
        answer: ex.answer,
      );
    default:
      return null;
  }
}

/// The landing point of a slide or flip, parsed from the last
/// step of the example, such as "The point moves to (5, 4)."
(double, double)? _targetPoint(MathExercise ex) {
  final m = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)')
      .allMatches(ex.steps.last)
      .toList();
  if (m.isEmpty) return null;
  final last = m.last;
  final x = _num(last.group(1)!);
  final y = _num(last.group(2)!);
  if (x == null || y == null) return null;
  return (x, y);
}

/// Bar chart values from "Ana read 8, Ben read 5, Cara read 12,
/// and Dan read 3." Returns values, labels and the index of the
/// bar the question asks about.
(List<double>, List<String>, int)? _barGraphValues(String question) {
  final values = <double>[];
  final labels = <String>[];
  for (final m in RegExp(r'([A-Z][a-z]+) read (\d+)').allMatches(question)) {
    labels.add(m.group(1)!);
    values.add(double.parse(m.group(2)!));
  }
  if (values.isEmpty) return null;
  var asked = 0;
  final ask = RegExp(r'How many books did ([A-Z][a-z]+) read').firstMatch(question);
  if (ask != null) {
    asked = labels.indexOf(ask.group(1)!);
    if (asked < 0) asked = 0;
  }
  return (values, labels, asked);
}

/// Line chart values from "Monday 12°C, Tuesday 15°C, ...".
/// Returns values, day labels and the index of the warmer day.
(List<double>, List<String>, int)? _lineGraphValues(String question) {
  const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  final values = <double>[];
  final labels = <String>[];
  for (final d in days) {
    final m = RegExp('$d (\\d+)').firstMatch(question);
    if (m == null) return null;
    labels.add(d.substring(0, 3));
    values.add(double.parse(m.group(1)!));
  }
  var asked = values.indexOf(values.reduce((a, b) => a > b ? a : b));
  return (values, labels, asked);
}

/// Pie values from "50% by bus, 25% walk, 15% by car, and 10%
/// by bike." Returns percents, labels and the index asked about.
(List<double>, List<String>, int)? _pieValues(String question) {
  final values = <double>[];
  final labels = <String>[];
  for (final m in RegExp(r'(\d+)% (?:by )?([a-z]+)').allMatches(question)) {
    values.add(double.parse(m.group(1)!));
    labels.add(m.group(2)!);
  }
  if (values.isEmpty) return null;
  var asked = 0;
  final ask = RegExp(r'How many students take the ([a-z]+)').firstMatch(question);
  if (ask != null) {
    asked = labels.indexOf(ask.group(1)!);
    if (asked < 0) asked = 0;
  }
  return (values, labels, asked);
}

/// Picks the visual for a topic. Grade and topic together pick
/// the generator, because some topic names repeat across grades
/// with different content.
AnimatedExample? _buildForTopic(MathExercise ex) {
  final key = '${ex.grade.number} ${ex.topic}';
  switch (key) {
    // Grade 5
    case '5 Adding 4 digit numbers':
      return _columnAddSub(ex, '+');
    case '5 Subtracting 4 digit numbers':
      return _columnAddSub(ex, '−');
    case '5 Multiplication facts':
      return _dotsFacts(ex, true);
    case '5 Division facts':
      return _dotsFacts(ex, false);
    case '5 Fractions with like denominators':
      return _barsAddFractions(ex);
    case '5 Adding decimals':
      return _columnDecimal(ex, '+');
    case '5 Subtracting decimals':
      return _columnDecimal(ex, '−');
    case '5 Percentages':
      return _barsPercent(ex, 25, 200);
    case '5 Comparing whole numbers':
      return _lineCompare(
        ex,
        values: const [45210, 45120, 45201, 45012],
        labels: const ['45,210', '45,120', '45,201', '45,012'],
        pick: 0,
      );
    case '5 Multiplying 2 digit numbers':
      return _columnMult(ex);
    case '5 Dividing 3 digit numbers':
      return _columnDivChunk(ex);
    case '5 Multiplying and dividing by unit fractions':
      return _barsWholeTimesFraction(ex);
    case '5 Equivalent fractions':
      return _barsEquivalentFractions(ex);
    case '5 Comparing fractions':
      return _barsCompareFractions(ex);
    case '5 Fractions of a set':
      return _barsFractionOf(ex);
    case '5 Comparing and ordering decimals':
      return _lineCompare(
        ex,
        values: const [0.45, 0.5, 0.54, 0.4],
        labels: const ['0.45', '0.5', '0.54', '0.4'],
        pick: 2,
      );
    case '5 Rounding decimals':
      return _lineRound(ex, 4.73, 4.7);
    case '5 Tenths and hundredths':
      return _barsOnePart(ex, 1, 10);
    case '5 Equivalent ratios and rates':
      return _barsRatio(ex, 2, 3, 2);
    case '5 Number patterns':
      return _tilesSequence(
        ex,
        tiles: const ['5', '9', '13', '17', '21'],
        highlight: 4,
        runningTotal: 'Each number goes up by 4',
      );
    case '5 Reading a bar graph':
    case '5 Angles in a triangle':
    case '5 Perimeter':
    case '5 Coordinate grid':
    case '5 Slides, flips, and turns':
      return _shapeAnimation(ex);
    case '5 Area of a rectangle':
      return _gridArea(ex, 8, 5);
    case '5 Probability':
      return _dotsProbability(ex, good: 3, total: 10, goodLabel: 'red');
    case '5 Mean, median, and mode':
      return _tilesSequence(
        ex,
        tiles: const ['3', '7', '5', '9', '6'],
        highlight: -1,
        runningTotal: '3 + 7 + 5 + 9 + 6 = 30, then 30 ÷ 5 = 6',
      );
    // Grade 6
    case '6 Adding integers':
      return _lineIntegerMove(ex, -4, 9);
    case '6 Subtracting integers':
      return _lineIntegerMove(ex, 3, -8);
    case '6 Dividing by a fraction':
      return _barsDivideByFraction(ex);
    case '6 Multiplying decimals':
      return _columnMultDecimal(ex);
    case '6 Multiplying 3 digit numbers':
      return _columnMultBig(ex);
    case '6 Long division':
      return _columnLongDiv(ex);
    case '6 Fractions with unlike denominators':
      return _barsAddFractions(ex);
    case '6 Whole numbers to 1,000,000':
      return _tilesPlaceValue(ex, '473205', 1, 'ten thousands');
    case '6 Comparing integers, decimals, and fractions':
      return _lineCompare(
        ex,
        values: const [-3, 0.5, 0.5, -1],
        labels: const ['−3', '0.5', '1/2', '−1'],
        pick: 0,
      );
    case '6 Rounding decimals':
      return _lineRound(ex, 4.73, 5);
    case '6 Divisibility rules':
      return _tilesSequence(
        ex,
        tiles: const ['1', '2', '3', '6'],
        highlight: 3,
        runningTotal: '1 + 2 + 3 = 6',
      );
    case '6 Prime factorization':
      return _tilesStages(ex, const [
        ['36'],
        ['6', '6'],
        ['2', '3', '2', '3'],
      ]);
    case '6 Mental math percents':
      return _barsPercent(ex, 10, 240);
    case '6 Multiplying fractions by a whole number':
      return _barsWholeTimesFraction(ex);
    case '6 Fraction of a whole number':
      return _barsFractionOf(ex);
    case '6 Ratios':
      return _barsRatioParts(ex, 3, 5);
    case '6 Growing patterns':
      return _tilesSequence(
        ex,
        tiles: const ['3', '6', '9', '12', '30'],
        highlight: 4,
        runningTotal: 'The 10th term is 3 × 10 = 30',
      );
    case '6 Mean average':
      return _tilesSequence(
        ex,
        tiles: const ['4', '8', '6', '10', '2'],
        highlight: -1,
        runningTotal: '4 + 8 + 6 + 10 + 2 = 30, then 30 ÷ 5 = 6',
      );
    case '6 Reading a broken line graph':
    case '6 Area of a parallelogram':
    case '6 Surface area of a rectangular prism':
    case '6 Complementary and supplementary angles':
    case '6 Quadrilaterals':
    case '6 Coordinate grid in four quadrants':
    case '6 Transformations':
    case '6 Area of a trapezoid':
    case '6 Volume of a rectangular prism':
      return _shapeAnimation(ex);
    case '6 Median and mode':
      return _tilesSequence(
        ex,
        tiles: const ['3', '5', '8', '9', '12'],
        highlight: 2,
        runningTotal: 'The middle number is 8',
      );
    case '6 Probability as a fraction, decimal, or percent':
      return _dotsProbability(ex, good: 4, total: 10, goodLabel: 'red');
    case '6 Independent events':
      return _dotsTwoEvents(ex, 2, 6);
    // Grade 7
    case '7 Adding and subtracting integers':
      return _lineIntegerMove(ex, -6, -4);
    case '7 Fractions with unlike denominators':
      return _barsAddFractions(ex);
    case '7 Factors and multiples':
      return _tilesStages(ex, const [
        ['1', '2', '3', '4', '6', '12'],
        ['1', '2', '3', '6', '9', '18'],
      ], highlightStage: 1, runningTotal: 'The greatest factor they share is 6');
    case '7 Exponents and square roots':
      return _gridExponent(ex, 9);
    case '7 Fractions, decimals, and percents':
    case '7 Common equivalents':
      return _barsOnePart(ex, 3, 4);
    case '7 Whole numbers to 1 billion':
      return _tilesPlaceValue(ex, '5342000000', 0, 'billions');
    case '7 Comparing and ordering rational numbers':
      return _lineCompare(
        ex,
        values: const [-0.5, -0.25, 0.3, -2],
        labels: const ['−0.5', '−1/4', '0.3', '−2'],
        pick: 2,
      );
    case '7 Numbers between two amounts':
      return _lineCompare(
        ex,
        values: const [0.25, 0.5, 0.33],
        labels: const ['0.25', '0.5', '0.33'],
        pick: 2,
      );
    case '7 Rounding decimals':
      return _lineRound(ex, 4.73, 5);
    case '7 Multiplying integers':
      return _lineMultInteger(ex, -3, 4);
    case '7 Dividing integers':
      return _lineDivInteger(ex, -12, 3);
    case '7 Multiplying fractions':
      return _gridMultiplyFractions(ex);
    case '7 Dividing fractions':
      return _barsDivideFractions(ex);
    case '7 Multiplying and dividing decimals':
      return _columnMultDecimal(ex);
    case '7 Multiplying 4 digit numbers':
      return _columnMultBig(ex);
    case '7 Percent increase and decrease':
      return _barsPercentIncrease(ex, 80, 25);
    case '7 Patterns with integers':
      return _tilesSequence(
        ex,
        tiles: const ['−2', '3', '8', '13', '18', '23'],
        highlight: 5,
        runningTotal: 'The 6th term is 23',
      );
    case '7 Reading a circle graph':
    case '7 Area of a circle':
    case '7 Volume of a cylinder':
    case '7 Scale and dilations':
    case '7 Circumference of a circle':
    case '7 Surface area of a cylinder':
    case '7 Transformations on a coordinate grid':
      return _shapeAnimation(ex);
    case '7 Independent events':
      return _dotsTwoEvents(ex, 2, 6);
    case '7 Mean, median, and mode changes':
      return _tilesSequence(
        ex,
        tiles: const ['4', '6', '8', '10', '20'],
        highlight: -1,
        runningTotal: '4 + 6 + 8 + 10 + 20 = 48, then 48 ÷ 5 = 9.6',
      );
    case '7 Dependent events':
      return _dotsDependent(ex, 3, 2);
    default:
      return null;
  }
}

// -----------------------------------------------------------------
// v1.4.0: a second way to solve it
// -----------------------------------------------------------------
// Every lesson gets a second animated worked example, below the
// first player, labelled "Another way to solve it". It teaches
// the same question type with a different method, picked from
// the strategies Ontario schools commonly teach, so the two
// players together cover what Cobus is likely to meet in class.
// The pairs, by topic group:
//   column addition and subtraction: breaking numbers apart by
//     place value, or jumps on a number line for decimals
//   multiplication facts: skip counting on a number line
//   division facts: jumping back on a number line
//   two digit multiplication: area model
//   three digit division: long division on paper
//   fractions: number lines against fraction bars, and bars
//     against number lines where the first player used lines
//   decimals: number lines against place value tiles
//   comparing and ordering: place value tiles against number
//     lines
//   rounding: place value tiles against number lines
//   integers: plus and minus chips, and dot groups for
//     multiplication and division
//   patterns and sequences: number lines against tiles
//   equations: number lines and working backwards against
//     the first player's method
//   ratios, rates and money: bars, dots and working lines
//     against the first player's method
//   statistics and probability: fair sharing, crossing off
//     and counting outcomes against tiles and dots
//   place value and factors: expanded form, prime factors
//     and divisibility checks against tiles
//   shapes, graphs and measurement: the same diagram kinds
//     as the first player, with a different working route
//     where one exists, and the text steps where the shape
//     itself is the method
// Where the first player already uses one of a pair, the
// second uses the other. Both players work the same example
// question wherever the methods allow it.

/// Picks the second method for a topic. Returns null when no
/// second method fits, and the caller falls back to the text
/// step animation.
AnimatedExample? _buildSecondForTopic(MathExercise ex) {
  final key = '${ex.grade.number} ${ex.topic}';
  switch (key) {
    // Grade 5
    case '5 Adding 4 digit numbers':
      return _linesBreakApart(ex, '+');
    case '5 Subtracting 4 digit numbers':
      return _linesBreakApart(ex, '−');
    case '5 Multiplication facts':
      return _lineSkipCount(ex);
    case '5 Division facts':
      return _lineDivJumps(ex);
    case '5 Fractions with like denominators':
      return _lineFractionAdd(ex);
    case '5 Adding decimals':
      return _lineJumpsAddSub(ex, '+');
    case '5 Subtracting decimals':
      return _linesBreakApart(ex, '−');
    case '5 Percentages':
      return _linePercent(ex);
    case '5 Comparing whole numbers':
      return _tilesCompareWhole(ex);
    case '5 Multiplying 2 digit numbers':
      return _gridAreaModel(ex);
    case '5 Dividing 3 digit numbers':
      return _columnLongDiv(ex);
    case '5 Multiplying and dividing by unit fractions':
      return _lineWholeTimesFraction(ex);
    case '5 Equivalent fractions':
      return _lineEquivalentFractions(ex);
    case '5 Comparing fractions':
      return _lineCompareFractions(ex);
    case '5 Fractions of a set':
      return _barsFractionOfSet(ex);
    case '5 Comparing and ordering decimals':
      return _tilesCompareDecimals(ex);
    case '5 Rounding decimals':
      return _tilesRound(ex);
    case '5 Tenths and hundredths':
      return _linesDivideBy10(ex);
    case '5 Equivalent ratios and rates':
      return _dotsRatio(ex);
    case '5 Number patterns':
      return _lineSequence(
        ex,
        values: const [5, 9, 13, 17, 21],
        labels: const ['5', '9', '13', '17', '21'],
        highlight: 4,
        step: '4',
      );
    case '5 One step equations':
      return _lineEquation(ex);
    case '5 Evaluating expressions':
      return _tilesSubstitute(ex);
    case '5 Inequalities':
      return _lineInequality(ex);
    case '5 Reading a bar graph':
      return _linesBarGraph(ex);
    case '5 Angles in a triangle':
      return _linesAnglesTriangle(ex);
    case '5 Metric conversions':
      return _lineConvert(ex);
    case '5 Area of a rectangle':
      return _linesAreaFormula(ex);
    case '5 Perimeter':
      return _linesPerimeter(ex);
    case '5 Coordinate grid':
      return _linesFindPoint(ex);
    case '5 Slides, flips, and turns':
      return _linesPointMove(ex);
    case '5 Mean, median, and mode':
      return _linesFairShare(ex);
    case '5 Probability':
      return _barsOnePart(ex, 3, 10);
    case '5 Best value':
      return _dotsBestValue(ex);
    case '5 Budgets':
      return _lineBudget(ex);
    case '5 Cost with tax':
      return _linesPercentBuild(ex);
    case '5 Unit rates':
      return _barsUnitRates(ex);
    // Grade 6
    case '6 Adding integers':
    case '6 Subtracting integers':
      return _tilesIntegerChips(ex);
    case '6 Dividing by a fraction':
      return _lineDivideByFraction(ex);
    case '6 Multiplying decimals':
      return _lineMultDecimal(ex);
    case '6 Multiplying 3 digit numbers':
      return _linesBoxModel(ex);
    case '6 Long division':
      return _columnDivChunkBig(ex);
    case '6 Fractions with unlike denominators':
      return _lineFractionAdd(ex);
    case '6 Whole numbers to 1,000,000':
      return _linesExpandedForm(ex);
    case '6 Comparing integers, decimals, and fractions':
      return _linesConversion(ex);
    case '6 Rounding decimals':
      return _tilesRound(ex);
    case '6 Divisibility rules':
      return _linesDivisibilityCheck(ex);
    case '6 Prime factorization':
      return _linesFactorTree(ex);
    case '6 Mental math percents':
      return _linePercent(ex);
    case '6 Dividing decimals':
      return _lineShareDecimal(ex);
    case '6 Multiplying fractions by a whole number':
      return _lineWholeTimesFraction(ex);
    case '6 Fraction of a whole number':
      return _barsFractionOfSet(ex);
    case '6 Multiplying by tenths':
    case '6 Dividing by decimal tenths':
      return _tilesShiftDecimal(ex);
    case '6 Ratios':
      return _linesCrossMultiplyRatio(ex);
    case '6 Unit rates':
      return _linesSimplifyDivide(ex);
    case '6 Growing patterns':
      return _lineSequence(
        ex,
        values: const [3, 6, 9, 12, 30],
        labels: const ['3', '6', '9', '12', '30'],
        highlight: 4,
        step: '3',
        arrowOnLast: false,
      );
    case '6 Two step equations':
      return _linesWorkBackwards(ex);
    case '6 Evaluating expressions':
      return _tilesSubstitute(ex);
    case '6 Combining like terms':
      return _tilesLikeTerms(ex);
    case '6 Inequalities':
      return _lineInequality(ex);
    case '6 Pattern rules with equations':
      return _lineSequence(
        ex,
        values: const [3, 7, 11, 15, 19, 23, 27, 31, 35, 39],
        labels: const ['3', '7', '11', '15', '19', '23', '27', '31', '35', '39'],
        highlight: 9,
        step: '4',
      );
    case '6 Mean average':
      return _linesFairShare(ex);
    case '6 Reading a broken line graph':
      return _linesLineGraph(ex);
    case '6 Area of a parallelogram':
      return _linesAreaFormula(ex);
    case '6 Surface area of a rectangular prism':
      return _linesSurfaceAreaFaces(ex);
    case '6 Complementary and supplementary angles':
      return _linesAnglesPair(ex);
    case '6 Quadrilaterals':
      return _linesQuadrilateral(ex);
    case '6 Coordinate grid in four quadrants':
      return _linesFindPoint(ex);
    case '6 Transformations':
      return _linesPointMove(ex);
    case '6 Median and mode':
      return _linesMedianCrossOff(ex);
    case '6 Probability as a fraction, decimal, or percent':
      return _barsOnePart(ex, 4, 10);
    case '6 Independent events':
      return _linesOutcomes(ex);
    case '6 Area of a trapezoid':
      return _linesTrapezoid(ex);
    case '6 Volume of a rectangular prism':
      return _linesVolumeLayers(ex);
    case '6 Simple interest':
      return _linesPerHundred(ex);
    case '6 Saving goals':
      return _linesHalve(ex);
    // Grade 7
    case '7 Adding and subtracting integers':
      return _tilesIntegerChips(ex);
    case '7 Fractions with unlike denominators':
      return _lineFractionAdd(ex);
    case '7 Factors and multiples':
      return _linesPrimeFactorsGCF(ex);
    case '7 Exponents and square roots':
      return _dotsExponent(ex);
    case '7 Fractions, decimals, and percents':
      return _lineFractionDecimal(ex);
    case '7 Common equivalents':
      return _linesCheckMultiply(ex);
    case '7 Whole numbers to 1 billion':
      return _linesExpandedForm(ex);
    case '7 Comparing and ordering rational numbers':
      return _linesConversion(ex);
    case '7 Numbers between two amounts':
      return _barsBetween(ex);
    case '7 Rounding decimals':
      return _tilesRound(ex);
    case '7 Multiplying integers':
      return _dotsMultInteger(ex);
    case '7 Dividing integers':
      return _dotsDivInteger(ex);
    case '7 Multiplying fractions':
      return _barsMultiplyFractions(ex);
    case '7 Dividing fractions':
      return _lineDivideFractions(ex);
    case '7 Multiplying and dividing decimals':
      return _lineMultDecimal(ex);
    case '7 Multiplying 4 digit numbers':
      return _linesBoxModel(ex);
    case '7 Percent increase and decrease':
      return _linesPercentIncrease2(ex);
    case '7 Patterns with integers':
      return _lineSequence(
        ex,
        values: const [-2, 3, 8, 13, 18, 23],
        labels: const ['−2', '3', '8', '13', '18', '23'],
        highlight: 5,
        step: '5',
      );
    case '7 Combining like terms':
      return _tilesLikeTerms(ex);
    case '7 Inequalities':
      return _lineInequality(ex);
    case '7 Evaluating expressions':
      return _tilesSubstitute(ex);
    case '7 Order of operations':
      return _tilesOrderOfOps(ex);
    case '7 Equations with x on both sides':
      return _linesBothSidesAlt(ex);
    case '7 Proportional relationships':
      return _barsProportional(ex);
    case '7 Reading a circle graph':
      return _linesPieValues(ex);
    case '7 Area of a circle':
      return _linesCircleArea(ex);
    case '7 Volume of a cylinder':
      return _linesCylinderVolume(ex);
    case '7 Scale and dilations':
      return _linesScale(ex);
    case '7 Circumference of a circle':
      return _linesCircumference(ex);
    case '7 Surface area of a cylinder':
      return _linesCylinderSurface(ex);
    case '7 Volume and capacity':
      return _lineConvert(ex);
    case '7 Transformations on a coordinate grid':
      return _linesFlip(ex);
    case '7 Independent events':
      return _linesOutcomes(ex);
    case '7 Mean, median, and mode changes':
      return _linesMeanChange(ex);
    case '7 Dependent events':
      return _linesTreeFractions(ex);
    case '7 Exchange rates':
      return _linesDoubleRate(ex);
    case '7 Interest on savings and loans':
      return _linesPerHundred(ex);
    case '7 Exchange rates, Canadian to US':
      return _linesGuessCheck(ex);
    case '7 Budgets for savings goals':
      return _linesTotalsRoute(ex);
    case '7 Comparing loan rates':
      return _linesOnePercent(ex);
    default:
      return null;
  }
}

// -----------------------------------------------------------------
// Second method helpers
// -----------------------------------------------------------------

/// Frames from a custom list of working lines, revealed one at
/// a time, the newest line highlighted. The last line states the
/// answer.
AnimatedExample _customLines(List<String> lines, String answer) {
  final frames = <AnimFrame>[];
  for (var i = 0; i < lines.length; i++) {
    frames.add(
      AnimFrame(
        caption: lines[i],
        visual: LinesVisual(
          lines: lines.sublist(0, i + 1),
          highlightLine: i,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.lines, answer: answer);
}

/// The place value parts of a whole number, largest first, such
/// as 2781 becomes 2000, 700, 80, 1.
List<int> _placeParts(int value) {
  final parts = <int>[];
  var place = 1;
  var rest = value;
  while (rest > 0) {
    final digit = rest % 10;
    if (digit != 0) parts.add(digit * place);
    rest ~/= 10;
    place *= 10;
  }
  return parts.reversed.toList();
}

/// The place value parts of a number, largest first, such as
/// 1.6 becomes 1 and 0.6, and 2781 becomes 2000, 700, 80, 1.
List<double> _decimalParts(double value) {
  final text = fmtNum(value);
  if (!text.contains('.')) {
    return _placeParts(value.toInt()).map((p) => p.toDouble()).toList();
  }
  final whole = int.parse(text.split('.')[0]);
  final frac = text.split('.')[1];
  final parts = <double>[];
  parts.addAll(_placeParts(whole).map((p) => p.toDouble()));
  var place = 0.1;
  for (var i = 0; i < frac.length; i++) {
    final digit = int.parse(frac[i]);
    if (digit != 0) parts.add(digit * place);
    place /= 10;
  }
  return parts;
}

// -----------------------------------------------------------------
// Second methods: addition and subtraction
// -----------------------------------------------------------------

/// Add or subtract in chunks: break the second number into
/// place value parts and add or take away one part at a time.
/// A different way from the column method, and the way many
/// classrooms teach mental maths.
AnimatedExample _linesBreakApart(MathExercise ex, String op) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final a = parsed.a;
  final b = parsed.b;
  final parts = _decimalParts(b);
  if (parts.isEmpty) return _linesAnimation(ex);
  final lines = <String>[];
  var running = a;
  for (final part in parts) {
    final before = running;
    running = op == '+' ? running + part : running - part;
    lines.add(
      '${fmtNum(before)} $op ${fmtNum(part)} = ${fmtNum(running)}.',
    );
  }
  lines.add(ex.steps.last);
  return _customLines(lines, ex.answer);
}

/// Add or subtract on a number line: jump by the place value
/// parts of the second number.
AnimatedExample _lineJumpsAddSub(MathExercise ex, String op) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final a = parsed.a;
  final b = parsed.b;
  final parts = _decimalParts(b);
  if (parts.isEmpty) return _linesAnimation(ex);
  final landings = <double>[a];
  var running = a;
  for (final part in parts) {
    running = op == '+' ? running + part : running - part;
    landings.add(running);
  }
  final lo = landings.reduce((x, y) => x < y ? x : y);
  final hi = landings.reduce((x, y) => x > y ? x : y);
  final pad = (hi - lo) * 0.15 + 0.05;
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: 'Start at ${fmtNum(a)}.',
      visual: NumberLineVisual(
        min: lo - pad,
        max: hi + pad,
        points: [LinePoint(value: a, label: fmtNum(a))],
      ),
    ),
  );
  for (var i = 0; i < parts.length; i++) {
    final to = landings[i + 1];
    final points = <LinePoint>[
      for (var j = 0; j <= i + 1; j++)
        LinePoint(
          value: landings[j],
          label: fmtNum(landings[j]),
          highlighted: j == i + 1,
          dim: j < i + 1,
        ),
    ];
    frames.add(
      AnimFrame(
        caption: i == parts.length - 1
            ? ex.steps.last
            : 'Jump ${op == '+' ? '+' : minus}${fmtNum(parts[i])} to ${fmtNum(to)}.',
        visual: NumberLineVisual(
          min: lo - pad,
          max: hi + pad,
          points: points,
          arrowFrom: landings[i],
          arrowTo: to,
          arrowLabel: op == '+'
              ? '+${fmtNum(parts[i])}'
              : '$minus${fmtNum(parts[i])}',
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Multiplication facts as jumps on a number line: count by the
/// second number, one jump for each group.
AnimatedExample _lineSkipCount(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final groups = parsed.a.toInt();
  final size = parsed.b.toInt();
  final total = groups * size;
  final frames = <AnimFrame>[];
  for (var g = 0; g <= groups; g++) {
    final points = <LinePoint>[
      for (var i = 0; i <= g; i++)
        LinePoint(
          value: (i * size).toDouble(),
          label: '${i * size}',
          highlighted: i == g && g > 0,
        ),
    ];
    frames.add(
      AnimFrame(
        caption: g == 0
            ? ex.steps.first
            : g == groups
                ? ex.steps.last
                : 'Jump $g of $groups: ${g * size}.',
        visual: NumberLineVisual(
          min: 0,
          max: (total + size).toDouble(),
          points: points,
          arrowFrom: g > 0 ? ((g - 1) * size).toDouble() : null,
          arrowTo: g > 0 ? (g * size).toDouble() : null,
          arrowLabel: g > 0 ? '+$size' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Division facts as jumps back on a number line: start at the
/// total and jump back by the divisor, counting the jumps.
AnimatedExample _lineDivJumps(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '÷') return _linesAnimation(ex);
  final total = parsed.a.toInt();
  final size = parsed.b.toInt();
  final jumps = total ~/ size;
  final frames = <AnimFrame>[];
  for (var j = 0; j <= jumps; j++) {
    final value = total - j * size;
    final points = <LinePoint>[
      for (var i = 0; i <= j; i++)
        LinePoint(
          value: (total - i * size).toDouble(),
          label: '${total - i * size}',
          highlighted: i == j && j > 0,
        ),
    ];
    frames.add(
      AnimFrame(
        caption: j == 0
            ? ex.steps.first
            : j == jumps
                ? ex.steps.last
                : 'Jump $j of $jumps back: $value left.',
        visual: NumberLineVisual(
          min: 0,
          max: (total + size).toDouble(),
          points: points,
          arrowFrom: j > 0 ? (total - (j - 1) * size).toDouble() : null,
          arrowTo: j > 0 ? value.toDouble() : null,
          arrowLabel: j > 0 ? '$minus$size' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

// -----------------------------------------------------------------
// Second methods: fractions
// -----------------------------------------------------------------

/// Adding fractions on a number line: mark the first fraction,
/// then jump by the second.
AnimatedExample _lineFractionAdd(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final f1 = fr[0].$1 / fr[0].$2;
  final f2 = fr[1].$1 / fr[1].$2;
  final sum = f1 + f2;
  final top = sum > 1 ? sum : 1.0;
  final label1 = '${fr[0].$1}/${fr[0].$2}';
  final labelSum = ex.answer;
  final max = top + 0.1;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: 0,
          max: max,
          points: [
            const LinePoint(value: 0, label: '0'),
            LinePoint(value: f1, label: label1),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: max,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: f1, label: label1, dim: true),
            LinePoint(value: sum, label: labelSum, highlighted: true),
          ],
          arrowFrom: f1,
          arrowTo: sum,
          arrowLabel: '+${fr[1].$1}/${fr[1].$2}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: max,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: f1, label: label1, dim: true),
            LinePoint(value: sum, label: labelSum, highlighted: true),
          ],
          arrowFrom: f1,
          arrowTo: sum,
          arrowLabel: '+${fr[1].$1}/${fr[1].$2}',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Comparing fractions on a number line: both fractions are
/// plotted, and the greater one is highlighted.
AnimatedExample _lineCompareFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final v1 = fr[0].$1 / fr[0].$2;
  final v2 = fr[1].$1 / fr[1].$2;
  final firstBigger = v1 > v2;
  final label1 = '${fr[0].$1}/${fr[0].$2}';
  final label2 = '${fr[1].$1}/${fr[1].$2}';
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: [
            const LinePoint(value: 0, label: '0'),
            LinePoint(value: v1, label: label1),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: v1, label: label1),
            LinePoint(value: v2, label: label2),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(
              value: v1,
              label: label1,
              highlighted: firstBigger,
              dim: !firstBigger,
            ),
            LinePoint(
              value: v2,
              label: label2,
              highlighted: !firstBigger,
              dim: firstBigger,
            ),
          ],
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Equivalent fractions on a number line: the same point is
/// marked on a line split into more parts.
AnimatedExample _lineEquivalentFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  var mult = 2;
  final m = RegExp(r'by (\d+)').firstMatch(ex.steps.first);
  if (m != null) mult = int.parse(m.group(1)!);
  final d2 = d * mult;
  final n2 = n * mult;
  List<LinePoint> ticks(int denom, int num, bool highlight) {
    return [
      for (var i = 0; i <= denom; i++)
        LinePoint(
          value: i / denom,
          label: i == num ? '$num/$denom' : '',
          highlighted: i == num && highlight,
          dim: i != num,
        ),
    ];
  }
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: ticks(d, n, true),
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: ticks(d2, n2, true),
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: ticks(d2, n2, true),
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// A fraction of a set as a bar: split the whole into equal
/// parts and shade the parts taken.
AnimatedExample _barsFractionOfSet(MathExercise ex) {
  final fr = _fractions(ex.question);
  final nums = _numbers(ex.question);
  if (fr.isEmpty || nums.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  // The total is the number that is not part of the fraction:
  // in "2/3 of 12" it is 12, in "24 counters, 1/3 are red"
  // it is 24.
  final total = nums
      .firstWhere((v) => v != n && v != d, orElse: () => nums.last)
      .toInt();
  final perPart = total ~/ d;
  final taken = perPart * n;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [BarSpec(segments: d, shaded: 0, label: '$total in all')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d,
              shaded: n,
              label: '$n/$d is $taken',
              highlighted: true,
            ),
          ],
          resultLabel: '$taken',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: d,
              shaded: n,
              label: '$n/$d is $taken',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// A whole number times a fraction as jumps on a number line:
/// jump by the fraction once for each whole.
AnimatedExample _lineWholeTimesFraction(MathExercise ex) {
  final fr = _fractions(ex.question);
  final nums = _numbers(ex.question);
  if (fr.isEmpty || nums.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  final whole = nums.first.toInt();
  final step = n / d;
  final total = whole * step;
  final frames = <AnimFrame>[];
  for (var i = 0; i <= whole; i++) {
    final value = i * step;
    final points = <LinePoint>[
      const LinePoint(value: 0, label: '0'),
      for (var j = 1; j <= i; j++)
        LinePoint(
          value: j * step,
          label: mixedStr(j * n, d),
          highlighted: j == i,
        ),
    ];
    frames.add(
      AnimFrame(
        caption: i == 0
            ? ex.steps.first
            : i == whole
                ? ex.steps.last
                : 'Jump $i of $whole: ${mixedStr(i * n, d)}.',
        visual: NumberLineVisual(
          min: 0,
          max: total + step,
          points: points,
          arrowFrom: i > 0 ? (i - 1) * step : null,
          arrowTo: i > 0 ? value : null,
          arrowLabel: i > 0 ? '+$n/$d' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Dividing by a fraction as jumps on a number line: jump by
/// the fraction until the whole is covered, and count the jumps.
AnimatedExample _lineDivideByFraction(MathExercise ex) {
  final fr = _fractions(ex.question);
  final nums = _numbers(ex.question);
  if (fr.isEmpty || nums.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  final whole = nums.first.toInt();
  final step = n / d;
  final jumps = (whole / step).round();
  final frames = <AnimFrame>[];
  for (var i = 0; i <= jumps; i++) {
    final value = i * step;
    final points = <LinePoint>[
      const LinePoint(value: 0, label: '0'),
      for (var j = 1; j <= i; j++)
        LinePoint(
          value: j * step,
          label: mixedStr(j * n, d),
          highlighted: j == i,
        ),
    ];
    frames.add(
      AnimFrame(
        caption: i == 0
            ? ex.steps.first
            : i == jumps
                ? ex.steps.last
                : 'Jump $i: ${mixedStr(i * n, d)}.',
        visual: NumberLineVisual(
          min: 0,
          max: whole + step,
          points: points,
          arrowFrom: i > 0 ? (i - 1) * step : null,
          arrowTo: i > 0 ? value : null,
          arrowLabel: i > 0 ? '+$n/$d' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Dividing fractions on a number line: count how many of the
/// second fraction fit in the first.
AnimatedExample _lineDivideFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final n1 = fr[0].$1;
  final d1 = fr[0].$2;
  final n2 = fr[1].$1;
  final d2 = fr[1].$2;
  final first = n1 / d1;
  final second = n2 / d2;
  final label1 = '$n1/$d1';
  final label2 = '$n2/$d2';
  final leftoverTop = n1 * d2 - d1 * n2;
  final leftover = mixedStr(leftoverTop, d1 * d2);
  final max = first + second;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: 0,
          max: max,
          points: [
            const LinePoint(value: 0, label: '0'),
            LinePoint(value: first, label: label1),
          ],
        ),
      ),
      AnimFrame(
        caption: leftoverTop == 0
            ? 'It fits exactly, with nothing left over.'
            : 'One $label2 fits, with $leftover left over.',
        visual: NumberLineVisual(
          min: 0,
          max: max,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: second, label: label2, highlighted: true),
            LinePoint(value: first, label: label1),
          ],
          arrowFrom: 0,
          arrowTo: second,
          arrowLabel: '1 group',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: max,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(value: second, label: label2, dim: true),
            LinePoint(value: first, label: label1, highlighted: true),
          ],
          arrowFrom: second,
          arrowTo: first,
          arrowLabel: 'part of a group',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Multiplying fractions as a bar: split each part again and
/// count the pieces.
AnimatedExample _barsMultiplyFractions(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final n1 = fr[0].$1;
  final d1 = fr[0].$2;
  final n2 = fr[1].$1;
  final d2 = fr[1].$2;
  final total = d1 * d2;
  final shaded = n1 * n2;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [BarSpec(segments: d1, shaded: n1, label: '$n1/$d1')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: total,
              shaded: shaded,
              label: '$shaded/$total',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: total,
              shaded: shaded,
              label: '$shaded/$total',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// A fraction as a decimal on a number line: the fraction point
/// sits between the tenths.
AnimatedExample _lineFractionDecimal(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  List<LinePoint> ticks(bool highlight) {
    return [
      for (var i = 0; i <= d; i++)
        LinePoint(
          value: i / d,
          label: i == n
              ? '$n/$d = ${ex.answer}'
              : i == 0
                  ? '0'
                  : i == d
                      ? '1'
                      : '',
          highlighted: i == n && highlight,
          dim: i != n,
        ),
    ];
  }
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: ticks(false),
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: ticks(true),
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: 0,
          max: 1.1,
          points: ticks(true),
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// A number between two fractions as bars: the middle fraction
/// sits between the other two.
AnimatedExample _barsBetween(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.length < 2) return _linesAnimation(ex);
  final a = fr[0];
  final b = fr[1];
  final ans = _fractions(ex.answer);
  if (ans.isEmpty) return _linesAnimation(ex);
  final mid = ans[0];
  final bars = [
    BarSpec(segments: a.$2, shaded: a.$1, label: '${a.$1}/${a.$2}'),
    BarSpec(
      segments: mid.$2,
      shaded: mid.$1,
      label: '${mid.$1}/${mid.$2}',
      highlighted: true,
    ),
    BarSpec(segments: b.$2, shaded: b.$1, label: '${b.$1}/${b.$2}'),
  ];
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(bars: [bars[0], bars[2]]),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(bars: bars),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(bars: bars, resultLabel: ex.answer),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// Common equivalents by checking: multiply the decimal by the
/// bottom and see if it matches the top.
AnimatedExample _linesCheckMultiply(MathExercise ex) {
  final fr = _fractions(ex.question);
  if (fr.isEmpty) return _linesAnimation(ex);
  final n = fr[0].$1;
  final d = fr[0].$2;
  final dec = ex.answerValue;
  final lines = [
    'Try ${ex.answer}: ${ex.answer} × $d = ${fmtNum(dec * d)}.',
    'That matches the top of $n/$d.',
    '$n/$d = ${ex.answer}.',
  ];
  return _customLines(lines, ex.answer);
}

// -----------------------------------------------------------------
// Second methods: multiplication and division
// -----------------------------------------------------------------

/// Multiplication as an area model: a rectangle with the two
/// numbers as its sides, filled one row at a time.
AnimatedExample _gridAreaModel(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  if (a * b > 200 || a > 30 || b > 30) return _linesAnimation(ex);
  final rows = b;
  final cols = a;
  final cellSize = cols > 10 ? 12.0 : 24.0;
  final frames = <AnimFrame>[];
  for (var r = 0; r <= rows; r++) {
    final cells = [
      for (var row = 0; row < rows; row++)
        [
          for (var col = 0; col < cols; col++)
            row < r ? GridCellState.highlight : GridCellState.empty,
        ],
    ];
    frames.add(
      AnimFrame(
        caption: r == 0
            ? ex.steps.first
            : r == rows
                ? ex.steps.last
                : 'Row ${r + 1}: ${cols * r} squares so far.',
        visual: GridVisual(
          rows: rows,
          cols: cols,
          cells: cells,
          colLabel: '$a across',
          rowLabel: '$b down',
          cellSize: cellSize,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.grid, answer: ex.answer);
}

/// The box model for big multiplication: split both numbers
/// into place value parts, multiply every pair of parts as
/// one box of the rectangle, then add the boxes row by row.
/// A different way from the stacked partial products.
AnimatedExample _linesBoxModel(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  final aParts = _placeParts(a);
  final bParts = _placeParts(b);
  if (aParts.isEmpty || bParts.isEmpty) return _linesAnimation(ex);

  String joinParts(List<int> parts) {
    if (parts.length == 1) return '${parts.single}';
    if (parts.length == 2) return '${parts[0]} and ${parts[1]}';
    final head = parts.sublist(0, parts.length - 1).join(', ');
    return '$head, and ${parts.last}';
  }

  final lines = <String>[
    'Split $a into ${joinParts(aParts)}.',
    'Split $b into ${joinParts(bParts)}.',
  ];
  var total = 0;
  for (final aPart in aParts) {
    var rowSum = 0;
    for (final bPart in bParts) {
      final box = aPart * bPart;
      rowSum += box;
      lines.add('$aPart × $bPart = $box.');
    }
    if (total == 0) {
      lines.add('The $aPart boxes add to $rowSum.');
    } else {
      lines.add('Add the $aPart boxes: $total + $rowSum = ${total + rowSum}.');
    }
    total += rowSum;
  }
  lines.add('All the boxes add to $total, so $a × $b = $total.');
  return _customLines(lines, ex.answer);
}

/// Long division the way it looks on paper: the quotient on
/// top, one digit at a time, with each subtraction shown
/// underneath.
AnimatedExample _columnLongDiv(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '÷') return _linesAnimation(ex);
  final dividend = parsed.a.toInt();
  final divisor = parsed.b.toInt();
  if (divisor <= 0 || dividend <= 0) return _linesAnimation(ex);
  final digits = dividend.toString().split('').map(int.parse).toList();
  final prefix = '$divisor)';
  final width = prefix.length + digits.length;
  final qDigits = <String>[];
  final hasDigit = <bool>[];
  final stepInfo = <({int partial, int q, int product, int remainder})>[];
  var partial = 0;
  var started = false;
  for (final d in digits) {
    partial = partial * 10 + d;
    if (!started && partial < divisor) {
      qDigits.add(' ');
      hasDigit.add(false);
      stepInfo.add((partial: partial, q: 0, product: 0, remainder: partial));
      continue;
    }
    started = true;
    final q = partial ~/ divisor;
    final product = q * divisor;
    final remainder = partial - product;
    qDigits.add('$q');
    hasDigit.add(true);
    stepInfo.add((partial: partial, q: q, product: product, remainder: remainder));
    partial = remainder;
  }
  if (!hasDigit.any((d) => d)) return _linesAnimation(ex);
  String quotientRow(int revealed) {
    final chars = List.filled(width, ' ');
    for (var i = 0; i < revealed && i < qDigits.length; i++) {
      chars[prefix.length + i] = qDigits[i];
    }
    return chars.join();
  }

  String rightAt(String text, int endCol) {
    final chars = List.filled(width, ' ');
    final start = endCol - text.length + 1;
    for (var i = 0; i < text.length; i++) {
      if (start + i >= 0 && start + i < width) {
        chars[start + i] = text[i];
      }
    }
    return chars.join();
  }

  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: 'Write $dividend under the bracket and $divisor outside.',
      visual: ColumnVisual(
        rows: [_cells(quotientRow(0)), _cells('$prefix$dividend')],
      ),
    ),
  );
  final rows = <String>[quotientRow(0), '$prefix$dividend'];
  final underlines = <int>[];
  for (var i = 0; i < stepInfo.length; i++) {
    if (!hasDigit[i]) continue;
    final info = stepInfo[i];
    rows[0] = quotientRow(i + 1);
    final endCol = prefix.length + i;
    rows.add(rightAt('$minus${info.product}', endCol));
    underlines.add(rows.length - 1);
    frames.add(
      AnimFrame(
        caption:
            '$divisor goes into ${info.partial} ${info.q} ${info.q == 1 ? 'time' : 'times'}. ${info.q} × $divisor = ${info.product}.',
        visual: ColumnVisual(
          rows: [for (final r in rows) _cells(r)],
          underlineRows: List.of(underlines),
        ),
      ),
    );
    rows.add(rightAt('${info.remainder}', endCol));
    final isLast = i == stepInfo.length - 1;
    frames.add(
      AnimFrame(
        caption: isLast
            ? ex.steps.last
            : '${info.partial} $minus ${info.product} = ${info.remainder}. Bring down the ${digits[i + 1]}.',
        visual: ColumnVisual(
          rows: [for (final r in rows) _cells(r)],
          underlineRows: List.of(underlines),
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.column, answer: ex.answer);
}

/// Multiplying a decimal as jumps on a number line: jump by
/// the decimal once for each whole number.
AnimatedExample _lineMultDecimal(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final a = parsed.a;
  if (a < 0) return _linesAnimation(ex);
  final b = parsed.b.toInt();
  final total = a * b;
  final frames = <AnimFrame>[];
  for (var i = 0; i <= b; i++) {
    final value = a * i;
    frames.add(
      AnimFrame(
        caption: i == 0
            ? ex.steps.first
            : i == b
                ? ex.steps.last
                : 'Jump $i of $b: ${fmtNum(value)}.',
        visual: NumberLineVisual(
          min: -a * 0.2,
          max: total + a * 0.2,
          points: [
            for (var j = 0; j <= i; j++)
              LinePoint(
                value: a * j,
                label: fmtNum(a * j),
                highlighted: j == i && i > 0,
              ),
          ],
          arrowFrom: i > 0 ? a * (i - 1) : null,
          arrowTo: i > 0 ? value : null,
          arrowLabel: i > 0 ? '+${fmtNum(a)}' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Dividing a decimal by sharing it into equal jumps on a
/// number line.
AnimatedExample _lineShareDecimal(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '÷') return _linesAnimation(ex);
  final a = parsed.a;
  if (a < 0) return _linesAnimation(ex);
  final b = parsed.b.toInt();
  final share = a / b;
  final frames = <AnimFrame>[];
  for (var i = 0; i <= b; i++) {
    final value = share * i;
    frames.add(
      AnimFrame(
        caption: i == 0
            ? ex.steps.first
            : i == b
                ? ex.steps.last
                : 'Jump $i of $b: ${fmtNum(value)}.',
        visual: NumberLineVisual(
          min: -share * 0.2,
          max: a + share * 0.2,
          points: [
            for (var j = 0; j <= i; j++)
              LinePoint(
                value: share * j,
                label: fmtNum(share * j),
                highlighted: j == i && i > 0,
              ),
          ],
          arrowFrom: i > 0 ? share * (i - 1) : null,
          arrowTo: i > 0 ? value : null,
          arrowLabel: i > 0 ? '+${fmtNum(share)}' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

// -----------------------------------------------------------------
// Second methods: integers
// -----------------------------------------------------------------

/// Adding integers with counters: plus chips and minus chips,
/// pairs cancel, and what is left is the answer.
AnimatedExample _tilesIntegerChips(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  final b2 = parsed.op == '−' ? -b : b;
  if (a == 0 || b2 == 0) return _linesAnimation(ex);
  final posA = a > 0 ? a : 0;
  final negA = a < 0 ? -a : 0;
  final posB = b2 > 0 ? b2 : 0;
  final negB = b2 < 0 ? -b2 : 0;
  final totalPos = posA + posB;
  final totalNeg = negA + negB;
  if (totalPos + totalNeg > 24) return _linesAnimation(ex);
  final pairs = totalPos < totalNeg ? totalPos : totalNeg;
  final result = a + b2;
  String chipsText(int value) {
    if (value > 0) return '$value plus chips';
    return '${-value} minus chips';
  }

  List<List<TileSpec>> chipRows(int crossPairs, bool highlightRest) {
    var crossedPosLeft = crossPairs;
    var crossedNegLeft = crossPairs;
    List<TileSpec> row(int pos, int neg) {
      final tiles = <TileSpec>[];
      for (var i = 0; i < pos; i++) {
        final crossed = crossedPosLeft > 0;
        if (crossed) crossedPosLeft--;
        tiles.add(
          TileSpec(
            '+',
            crossed
                ? TileState.crossed
                : highlightRest
                    ? TileState.highlight
                    : TileState.normal,
          ),
        );
      }
      for (var i = 0; i < neg; i++) {
        final crossed = crossedNegLeft > 0;
        if (crossed) crossedNegLeft--;
        tiles.add(
          TileSpec(
            minus,
            crossed
                ? TileState.crossed
                : highlightRest
                    ? TileState.highlight
                    : TileState.normal,
          ),
        );
      }
      return tiles;
    }

    return [row(posA, negA), row(posB, negB)];
  }

  final frames = <AnimFrame>[
    AnimFrame(
      caption: 'Start with ${chipsText(a)}.',
      visual: TilesVisual(
        rows: [chipRows(0, false).first],
      ),
    ),
    AnimFrame(
      caption: parsed.op == '−'
          ? 'Taking away ${fmtNum(b.toDouble())} is the same as adding ${fmtNum(b2.toDouble())}.'
          : 'Add ${chipsText(b2)}.',
      visual: TilesVisual(rows: chipRows(0, false)),
    ),
    AnimFrame(
      caption: pairs == 0
          ? 'No pairs cancel.'
          : pairs == 1
              ? 'One pair cancels out.'
              : '$pairs pairs cancel out.',
      visual: TilesVisual(rows: chipRows(pairs, false)),
    ),
    AnimFrame(
      caption: ex.steps.last,
      visual: TilesVisual(
        rows: chipRows(pairs, true),
        runningTotal: result == 0
            ? 'No chips are left, so the answer is ${ex.answer}'
            : '${chipsText(result)} are left, so the answer is ${ex.answer}',
      ),
    ),
  ];
  return AnimatedExample(frames: frames, kind: AnimKind.tiles, answer: ex.answer);
}

/// Multiplying integers as groups of counters.
AnimatedExample _dotsMultInteger(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '×') return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  if (b <= 0 || b > 12 || a.abs() > 12) return _linesAnimation(ex);
  final perGroup = a.abs();
  final frames = <AnimFrame>[
    AnimFrame(
      caption: ex.steps.first,
      visual: DotsVisual(
        groups: const [],
        countLabel: '$b groups of ${fmtNum(a.toDouble())}',
      ),
    ),
    for (var g = 1; g <= b; g++)
      AnimFrame(
        caption: g == b ? ex.steps.last : 'Group $g: ${fmtNum((g * a).toDouble())} so far.',
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < g; i++)
              DotsGroup(
                count: perGroup,
                shaded: perGroup,
                highlighted: i == g - 1,
                label: fmtNum(a.toDouble()),
              ),
          ],
          countLabel: '${g * a}',
        ),
      ),
  ];
  return AnimatedExample(frames: frames, kind: AnimKind.dots, answer: ex.answer);
}

/// Dividing integers by sharing counters into equal groups.
AnimatedExample _dotsDivInteger(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null || parsed.op != '÷') return _linesAnimation(ex);
  final a = parsed.a.toInt();
  final b = parsed.b.toInt();
  if (b <= 0 || b > 12 || a % b != 0) return _linesAnimation(ex);
  final perGroup = a.abs() ~/ b;
  final each = a ~/ b;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: DotsVisual(
          groups: const [],
          countLabel: '${fmtNum(a.toDouble())} shared into $b groups',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < b; i++)
              DotsGroup(
                count: perGroup,
                shaded: perGroup,
                label: fmtNum(each.toDouble()),
              ),
          ],
          countLabel: 'Each group has ${fmtNum(each.toDouble())}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < b; i++)
              DotsGroup(
                count: perGroup,
                shaded: perGroup,
                highlighted: true,
                label: fmtNum(each.toDouble()),
              ),
          ],
          countLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.dots,
    answer: ex.answer,
  );
}

// -----------------------------------------------------------------
// Second methods: comparing, rounding and place value
// -----------------------------------------------------------------

/// Comparing whole numbers with place value tiles: the two
/// largest numbers are lined up and the first digit that differs
/// is highlighted.
AnimatedExample _tilesCompareWhole(MathExercise ex) {
  final nums = _commaNumbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final sorted = [...nums]..sort((a, b) => b.compareTo(a));
  final first = sorted[0].toInt();
  final second = sorted[1].toInt();
  final s1 = first.toString();
  final s2 = second.toString();
  var diff = 0;
  while (diff < s1.length && diff < s2.length && s1[diff] == s2[diff]) {
    diff++;
  }
  if (diff >= s1.length || diff >= s2.length) return _linesAnimation(ex);
  List<TileSpec> row(String s, bool highlight) {
    return [
      for (var i = 0; i < s.length; i++)
        TileSpec(
          s[i],
          highlight && i == diff ? TileState.highlight : TileState.normal,
        ),
    ];
  }

  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(rows: [row(s1, false), row(s2, false)]),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: TilesVisual(rows: [row(s1, true), row(s2, true)]),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [row(s1, true), row(s2, true)],
          runningTotal: '${fmtInt(first)} is the largest',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Comparing decimals with place value tiles: the two largest
/// decimals are lined up and the first digit that differs is
/// highlighted.
AnimatedExample _tilesCompareDecimals(MathExercise ex) {
  final nums = _commaNumbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final sorted = [...nums]..sort((a, b) => b.compareTo(a));
  final first = fmtNum(sorted[0]);
  final second = fmtNum(sorted[1]);
  final fracLen = [
    first.contains('.') ? first.split('.')[1].length : 0,
    second.contains('.') ? second.split('.')[1].length : 0,
  ].reduce((a, b) => a > b ? a : b);
  String align(String text) {
    final parts = text.split('.');
    final frac = (parts.length > 1 ? parts[1] : '').padRight(fracLen, '0');
    return '${parts[0]}.$frac';
  }

  final s1 = align(first);
  final s2 = align(second);
  var diff = 0;
  while (diff < s1.length && diff < s2.length && s1[diff] == s2[diff]) {
    diff++;
  }
  if (diff >= s1.length) return _linesAnimation(ex);
  List<TileSpec> row(String s, bool highlight) {
    return [
      for (var i = 0; i < s.length; i++)
        TileSpec(
          s[i],
          highlight && i == diff ? TileState.highlight : TileState.normal,
        ),
    ];
  }

  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(rows: [row(s1, false), row(s2, false)]),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: TilesVisual(rows: [row(s1, true), row(s2, true)]),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [row(s1, true), row(s2, true)],
          runningTotal: '$first is the largest',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Rounding with place value tiles: the digit that decides is
/// highlighted.
AnimatedExample _tilesRound(MathExercise ex) {
  final m = RegExp(
    r'Round ([−\-]?[0-9]+(\.[0-9]+)?) to the nearest (tenth|whole number)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final text = m.group(1)!.replaceAll(minus, '-');
  final place = m.group(3)!;
  final dotIndex = text.indexOf('.');
  if (dotIndex < 0) return _linesAnimation(ex);
  final wholeDigits = dotIndex;
  final targetPlaces = place == 'tenth' ? 1 : 0;
  final examinedIndex = wholeDigits + targetPlaces;
  final digits = text.replaceAll('.', '').split('');
  if (examinedIndex >= digits.length) return _linesAnimation(ex);
  final digit = int.parse(digits[examinedIndex]);
  final roundsUp = digit >= 5;
  final highlightPos = examinedIndex + 1;
  List<TileSpec> row(bool highlight) {
    return [
      for (var i = 0; i < text.length; i++)
        TileSpec(
          text[i],
          highlight && i == highlightPos
              ? TileState.highlight
              : TileState.normal,
        ),
    ];
  }

  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(rows: [row(false)]),
      ),
      AnimFrame(
        caption: roundsUp
            ? 'The digit is $digit. 5 or more, so round up.'
            : 'The digit is $digit. Less than 5, so round down.',
        visual: TilesVisual(rows: [row(true)]),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [row(true)],
          runningTotal: 'Rounds to ${ex.answer}',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Place value as expanded form: write the number as a sum of
/// its parts.
AnimatedExample _linesExpandedForm(MathExercise ex) {
  final nums = _commaNumbers(ex.question);
  if (nums.isEmpty) return _linesAnimation(ex);
  final value = nums.last.toInt();
  final text = fmtInt(value);
  final digits = value.toString().split('');
  final parts = <String>[];
  for (var i = 0; i < digits.length; i++) {
    final d = int.parse(digits[i]);
    if (d == 0) continue;
    final place = digits.length - 1 - i;
    parts.add(fmtInt(d * _pow10(place)));
  }
  if (parts.isEmpty) return _linesAnimation(ex);
  final lines = [
    '$text = ${parts.join(' + ')}.',
    ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Multiplying or dividing by 0.1 as a decimal point shift.
AnimatedExample _tilesShiftDecimal(MathExercise ex) {
  final parsed = _binary(ex.question);
  if (parsed == null) return _linesAnimation(ex);
  final a = parsed.a;
  final op = parsed.op;
  if (parsed.b != 0.1) return _linesAnimation(ex);
  final digits = a.toInt().toString().split('');
  List<TileSpec> tiles(List<String> chars, {int highlight = -1}) {
    return [
      for (var i = 0; i < chars.length; i++)
        TileSpec(
          chars[i],
          i == highlight ? TileState.highlight : TileState.normal,
        ),
    ];
  }

  if (op == '×') {
    List<String> shifted;
    if (digits.length > 1) {
      shifted = [...digits]..insert(digits.length - 1, '.');
    } else {
      shifted = ['0', '.', digits[0]];
    }
    return AnimatedExample(
      frames: [
        AnimFrame(
          caption: ex.steps.first,
          visual: TilesVisual(rows: [tiles(digits)]),
        ),
        AnimFrame(
          caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
          visual: TilesVisual(
            rows: [tiles(shifted, highlight: digits.length - 1)],
            runningTotal: '${fmtNum(a)} × 0.1 = ${ex.answer}',
          ),
        ),
        AnimFrame(
          caption: ex.steps.last,
          visual: TilesVisual(
            rows: [tiles(shifted)],
            runningTotal: '${fmtNum(a)} × 0.1 = ${ex.answer}',
          ),
        ),
      ],
      kind: AnimKind.tiles,
      answer: ex.answer,
    );
  }
  if (op != '÷') return _linesAnimation(ex);
  final shifted = [...digits, '0'];
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(rows: [tiles(digits)]),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: TilesVisual(
          rows: [tiles(shifted, highlight: shifted.length - 1)],
          runningTotal: '${fmtNum(a)} ÷ 0.1 = ${ex.answer}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [tiles(shifted)],
          runningTotal: '${fmtNum(a)} ÷ 0.1 = ${ex.answer}',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Dividing by 10 as a place value shift: the digits move one
/// place to the right.
AnimatedExample _linesDivideBy10(MathExercise ex) {
  final m = RegExp(r'1/10 of (\d+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final value = int.parse(m.group(1)!);
  final answer = value ~/ 10;
  final lines = [
    'Dividing by 10 moves the digits one place to the right.',
    '$value becomes $answer.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

// -----------------------------------------------------------------
// Second methods: algebra
// -----------------------------------------------------------------

/// Evaluating an expression by working out each part first:
/// each part becomes a tile, then the tiles are replaced by
/// their values.
AnimatedExample _tilesSubstitute(MathExercise ex) {
  final expr = ex.steps.first.split(': ').last.replaceAll(
    RegExp(r'\.$'),
    '',
  );
  final tokens = expr.split(RegExp(r' \+ | − '));
  final opMatches = RegExp(r' \+ | − ')
      .allMatches(expr)
      .map((m) => m.group(0)!.trim())
      .toList();
  if (tokens.length < 2 || opMatches.length != tokens.length - 1) {
    return _linesAnimation(ex);
  }
  double evalTerm(String term) {
    final t = term.trim();
    if (t.contains('×')) {
      final p = t.split('×');
      return double.parse(p[0].trim()) * double.parse(p[1].trim());
    }
    if (t.contains('÷')) {
      final p = t.split('÷');
      return double.parse(p[0].trim()) / double.parse(p[1].trim());
    }
    return double.parse(t);
  }

  final values = tokens.map(evalTerm).toList();
  List<TileSpec> tiles(List<String> labels, {int highlight = -1}) {
    return [
      for (var i = 0; i < labels.length; i++)
        TileSpec(
          labels[i],
          i == highlight ? TileState.highlight : TileState.normal,
        ),
    ];
  }

  final termTiles = <String>[tokens[0].trim()];
  for (var i = 1; i < tokens.length; i++) {
    termTiles.add('${opMatches[i - 1]} ${tokens[i].trim()}');
  }
  final valueTiles = <String>[fmtNum(values[0])];
  for (var i = 1; i < values.length; i++) {
    valueTiles.add('${opMatches[i - 1]} ${fmtNum(values[i])}');
  }
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(rows: [tiles(termTiles)]),
      ),
      AnimFrame(
        caption: 'Work out each part first.',
        visual: TilesVisual(rows: [tiles(valueTiles, highlight: 1)]),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [tiles(valueTiles, highlight: 1)],
          runningTotal: 'The value is ${ex.answer}',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Combining like terms by grouping the tiles with the same
/// letter.
AnimatedExample _tilesLikeTerms(MathExercise ex) {
  final terms = <({int coef, String letter})>[];
  for (final m in RegExp(r'(\d+)([a-z])').allMatches(ex.question)) {
    terms.add((coef: int.parse(m.group(1)!), letter: m.group(2)!));
  }
  if (terms.length < 2) return _linesAnimation(ex);
  final order = <String>[];
  final sums = <String, int>{};
  for (final t in terms) {
    sums[t.letter] = (sums[t.letter] ?? 0) + t.coef;
    if (!order.contains(t.letter)) order.add(t.letter);
  }
  String? grouped;
  for (final letter in order) {
    if (terms.where((t) => t.letter == letter).length > 1) {
      grouped = letter;
      break;
    }
  }
  if (grouped == null) return _linesAnimation(ex);
  final groupedTerms = terms.where((t) => t.letter == grouped).toList();
  final groupCaption =
      '${groupedTerms.map((t) => '${t.coef}$grouped').join(' + ')} = ${sums[grouped]}$grouped.';
  List<TileSpec> tiles(List<String> labels, {String? highlightLetter}) {
    return [
      for (final label in labels)
        TileSpec(
          label,
          highlightLetter != null && label.endsWith(highlightLetter)
              ? TileState.highlight
              : TileState.normal,
        ),
    ];
  }

  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(
          rows: [
            tiles([
              for (final t in terms) '${t.coef}${t.letter}',
            ]),
          ],
        ),
      ),
      AnimFrame(
        caption: groupCaption,
        visual: TilesVisual(
          rows: [
            tiles(
              [for (final t in terms) '${t.coef}${t.letter}'],
              highlightLetter: grouped,
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [
            tiles([
              for (final letter in order) '${sums[letter]}$letter',
            ]),
          ],
          runningTotal: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// Order of operations with tiles: the multiplication is one
/// tile, worked out first.
AnimatedExample _tilesOrderOfOps(MathExercise ex) {
  final m = RegExp(
    r'What is ([0-9]+) \+ ([0-9]+) × ([0-9]+)\?',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final a = int.parse(m.group(1)!);
  final b = int.parse(m.group(2)!);
  final c = int.parse(m.group(3)!);
  final product = b * c;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: TilesVisual(
          rows: [
            [TileSpec('$a'), TileSpec('$b × $c')],
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: TilesVisual(
          rows: [
            [TileSpec('$a'), TileSpec('$product', TileState.highlight)],
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: TilesVisual(
          rows: [
            [TileSpec('${a + product}', TileState.highlight)],
          ],
          runningTotal: '$a + $product = ${a + product}',
        ),
      ),
    ],
    kind: AnimKind.tiles,
    answer: ex.answer,
  );
}

/// One step equations on a number line: start at the answer
/// side and jump back by what was added.
AnimatedExample _lineEquation(MathExercise ex) {
  final m = RegExp(
    r'x ([+−]) ([0-9]+) = ([0-9]+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final op = m.group(1)!;
  final b = int.parse(m.group(2)!);
  final c = int.parse(m.group(3)!);
  final target = op == '+' ? c - b : c + b;
  final lo = [c, target, 0].reduce((x, y) => x < y ? x : y);
  final hi = [c, target, 0].reduce((x, y) => x > y ? x : y);
  final pad = (hi - lo) * 0.2 + 1;
  final min = lo - pad;
  final max = hi + pad;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: min,
          max: max,
          points: [LinePoint(value: c.toDouble(), label: '$c')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: min,
          max: max,
          points: [
            LinePoint(value: c.toDouble(), label: '$c', dim: true),
            LinePoint(
              value: target.toDouble(),
              label: 'x = $target',
              highlighted: true,
            ),
          ],
          arrowFrom: c.toDouble(),
          arrowTo: target.toDouble(),
          arrowLabel: op == '+' ? '$minus$b' : '+$b',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: min,
          max: max,
          points: [
            LinePoint(value: c.toDouble(), label: '$c', dim: true),
            LinePoint(
              value: target.toDouble(),
              label: 'x = $target',
              highlighted: true,
            ),
          ],
          arrowFrom: c.toDouble(),
          arrowTo: target.toDouble(),
          arrowLabel: op == '+' ? '$minus$b' : '+$b',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Two step equations by working backwards: undo the last step
/// first.
AnimatedExample _linesWorkBackwards(MathExercise ex) {
  final m = RegExp(
    r'([0-9]+)x ([+−]) ([0-9]+) = ([0-9]+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final a = int.parse(m.group(1)!);
  final op = m.group(2)!;
  final b = int.parse(m.group(3)!);
  final c = int.parse(m.group(4)!);
  final afterFirst = op == '+' ? c - b : c + b;
  final x = afterFirst ~/ a;
  final lines = [
    'Work backwards from $c.',
    op == '+'
        ? 'Undo +$b: $c $minus $b = $afterFirst.'
        : 'Undo $minus$b: $c + $b = $afterFirst.',
    'Undo ×$a: $afterFirst ÷ $a = $x.',
    'x = $x.',
  ];
  return _customLines(lines, ex.answer);
}

/// Equations with x on both sides, solved the other way round:
/// take the plain number off first, then the x terms.
AnimatedExample _linesBothSidesAlt(MathExercise ex) {
  final m = RegExp(
    r'([0-9]+)x ([+−]) ([0-9]+) = ([0-9]+)x ([+−]) ([0-9]+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final a = int.parse(m.group(1)!);
  final b = _signed(m.group(2)!, int.parse(m.group(3)!));
  final c = int.parse(m.group(4)!);
  final d = _signed(m.group(5)!, int.parse(m.group(6)!));
  final const2 = d - b;
  final coefDiff = a - c;
  String term(int coef) {
    if (coef == 1) return 'x';
    if (coef == -1) return '${minus}x';
    return '${fmtNum(coef.toDouble())}x';
  }

  String signed(int v) {
    if (v >= 0) return '+ ${fmtNum(v.toDouble())}';
    return '$minus ${fmtNum(v.abs().toDouble())}';
  }

  final lines = [
    'Take ${fmtNum(b.abs().toDouble())} from both sides: ${term(a)} = ${term(c)} ${signed(const2)}.',
    'Take ${term(c)} from both sides: ${term(coefDiff)} = ${fmtNum(const2.toDouble())}.',
    'x = ${ex.answer}.',
  ];
  return _customLines(lines, ex.answer);
}

/// A number pattern plotted on a number line: the terms appear
/// one at a time, and the next term is highlighted.
AnimatedExample _lineSequence(
  MathExercise ex, {
  required List<double> values,
  required List<String> labels,
  required int highlight,
  required String step,
  bool arrowOnLast = true,
}) {
  final min = values.reduce((a, b) => a < b ? a : b);
  final max = values.reduce((a, b) => a > b ? a : b);
  final span = (max - min).abs();
  final pad = span * 0.1 + 1;
  final frames = <AnimFrame>[];
  for (var i = 0; i < values.length; i++) {
    final isLast = i == values.length - 1;
    frames.add(
      AnimFrame(
        caption: i == 0
            ? ex.steps.first
            : isLast
                ? ex.steps.last
                : 'Each term goes up by $step.',
        visual: NumberLineVisual(
          min: min - pad,
          max: max + pad,
          points: [
            for (var j = 0; j <= i; j++)
              LinePoint(
                value: values[j],
                label: labels[j],
                highlighted: j == i && i == highlight,
                dim: j < i,
              ),
          ],
          arrowFrom: i > 0 && !(isLast && !arrowOnLast) ? values[i - 1] : null,
          arrowTo: i > 0 && !(isLast && !arrowOnLast) ? values[i] : null,
          arrowLabel: i > 0 && !(isLast && !arrowOnLast) ? '+$step' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Inequalities on a number line: the number that works is
/// marked, and the first number that does not work is marked too.
AnimatedExample _lineInequality(MathExercise ex) {
  final work = ex.answerValue.toInt();
  final fail = work + 1;
  final lo = work - 2;
  final hi = fail + 2;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: lo.toDouble(),
          max: hi.toDouble(),
          points: [
            LinePoint(value: work.toDouble(), label: '$work'),
            LinePoint(value: fail.toDouble(), label: '$fail'),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: lo.toDouble(),
          max: hi.toDouble(),
          points: [
            LinePoint(
              value: work.toDouble(),
              label: '$work',
              highlighted: true,
            ),
            LinePoint(value: fail.toDouble(), label: '$fail', dim: true),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: lo.toDouble(),
          max: hi.toDouble(),
          points: [
            LinePoint(
              value: work.toDouble(),
              label: '$work',
              highlighted: true,
            ),
            LinePoint(value: fail.toDouble(), label: '$fail', dim: true),
          ],
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

// -----------------------------------------------------------------
// Second methods: ratios, rates and money
// -----------------------------------------------------------------

/// Ratios by cross multiplying: match the ratio to the known
/// number of boys.
AnimatedExample _linesCrossMultiplyRatio(MathExercise ex) {
  final ratio = RegExp(r'(\d+):(\d+)').firstMatch(ex.question);
  final known = RegExp(r'There are (\d+) boys').firstMatch(ex.question);
  if (ratio == null || known == null) return _linesAnimation(ex);
  final a = int.parse(ratio.group(1)!);
  final b = int.parse(ratio.group(2)!);
  final knownBoys = int.parse(known.group(1)!);
  final girls = knownBoys * b ~/ a;
  final lines = [
    '$a boys is to $b girls as $knownBoys boys is to ? girls.',
    '$a × ? = $b × $knownBoys = ${b * knownBoys}.',
    '? = ${b * knownBoys} ÷ $a = $girls.',
    'There are $girls girls.',
  ];
  return _customLines(lines, ex.answer);
}

/// A proportional relationship as a bar: one bar split into
/// equal parts, each part worth the same.
AnimatedExample _barsProportional(MathExercise ex) {
  final m = RegExp(
    r'(\d+) kg of apples costs \$(\d+)\. How much do (\d+) kg cost\?',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final a = int.parse(m.group(1)!);
  final cost = int.parse(m.group(2)!);
  final b = int.parse(m.group(3)!);
  final unit = cost ~/ a;
  final total = unit * b;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(segments: b, shaded: a, label: '$a kg is \$$cost'),
          ],
        ),
      ),
      AnimFrame(
        caption: 'Each part is worth \$$unit.',
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: b,
              shaded: a,
              label: '1 kg is \$$unit',
              highlighted: true,
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: b,
              shaded: b,
              label: '$b kg is \$$total',
              highlighted: true,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// Tax as a percent built up from 10% and the rest.
AnimatedExample _linesPercentBuild(MathExercise ex) {
  final m = RegExp(
    r'A toy costs \$(\d+)\. Tax is (\d+)%\.',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final price = int.parse(m.group(1)!);
  final rate = int.parse(m.group(2)!);
  final tens = rate ~/ 10 * 10;
  final ones = rate % 10;
  final tenPart = price * tens ~/ 100;
  final onePart = price * ones / 100;
  final total = price * rate / 100;
  final lines = <String>[
    '$tens% of \$$price is \$${fmtNum(tenPart.toDouble())}.',
    if (ones > 0) '$ones% of \$$price is \$${fmtNum(onePart)}.',
    '\$${fmtNum(tenPart.toDouble())} + \$${fmtNum(onePart)} = \$${fmtNum(total)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Unit rates as two bars: each pack split into the number of
/// pens, so the cost of one pen shows.
AnimatedExample _barsUnitRates(MathExercise ex) {
  final m = RegExp(
    r'Pack A: (\d+) pens for \$(\d+)\. Pack B: (\d+) pens for \$(\d+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final aCount = int.parse(m.group(1)!);
  final aCost = int.parse(m.group(2)!);
  final bCount = int.parse(m.group(3)!);
  final bCost = int.parse(m.group(4)!);
  final aUnit = aCost / aCount;
  final bUnit = bCost / bCount;
  final cheaperB = bUnit < aUnit;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: aCount,
              shaded: aCount,
              label: 'Pack A: \$${fmtNum(aUnit)} each',
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: aCount,
              shaded: aCount,
              label: 'Pack A: \$${fmtNum(aUnit)} each',
            ),
            BarSpec(
              segments: bCount,
              shaded: bCount,
              label: 'Pack B: \$${fmtNum(bUnit)} each',
            ),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: BarsVisual(
          bars: [
            BarSpec(
              segments: aCount,
              shaded: aCount,
              label: 'Pack A: \$${fmtNum(aUnit)} each',
              highlighted: !cheaperB,
            ),
            BarSpec(
              segments: bCount,
              shaded: bCount,
              label: 'Pack B: \$${fmtNum(bUnit)} each',
              highlighted: cheaperB,
            ),
          ],
          resultLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.bars,
    answer: ex.answer,
  );
}

/// Best value by sharing the cost into equal groups, one group
/// per pen.
AnimatedExample _dotsBestValue(MathExercise ex) {
  final m = RegExp(r'A pack of (\d+) pens costs \$(\d+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final count = int.parse(m.group(1)!);
  final cost = int.parse(m.group(2)!);
  final each = cost ~/ count;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: DotsVisual(
          groups: const [],
          countLabel: '\$$cost shared into $count groups',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < count; i++)
              DotsGroup(count: each, shaded: each, label: 'Pen ${i + 1}'),
          ],
          countLabel: 'Each pen costs \$$each',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < count; i++)
              DotsGroup(
                count: each,
                shaded: each,
                highlighted: true,
                label: 'Pen ${i + 1}',
              ),
          ],
          countLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.dots,
    answer: ex.answer,
  );
}

/// A budget on a number line: start with what she had and jump
/// back by each purchase.
AnimatedExample _lineBudget(MathExercise ex) {
  final amounts = _commaNumbers(ex.question);
  if (amounts.length < 3) return _linesAnimation(ex);
  final start = amounts[0];
  final spend1 = amounts[1];
  final spend2 = amounts[2];
  final after1 = start - spend1;
  final after2 = after1 - spend2;
  final pad = start * 0.1 + 1;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: -pad,
          max: start + pad,
          points: [LinePoint(value: start, label: '\$${fmtNum(start)}')],
        ),
      ),
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: -pad,
          max: start + pad,
          points: [
            LinePoint(value: start, label: '\$${fmtNum(start)}', dim: true),
            LinePoint(
              value: after1,
              label: '\$${fmtNum(after1)}',
              highlighted: true,
            ),
          ],
          arrowFrom: start,
          arrowTo: after1,
          arrowLabel: '$minus\$${fmtNum(spend1)}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: -pad,
          max: start + pad,
          points: [
            LinePoint(value: start, label: '\$${fmtNum(start)}', dim: true),
            LinePoint(
              value: after1,
              label: '\$${fmtNum(after1)}',
              dim: true,
            ),
            LinePoint(
              value: after2,
              label: '\$${fmtNum(after2)}',
              highlighted: true,
            ),
          ],
          arrowFrom: after1,
          arrowTo: after2,
          arrowLabel: '$minus\$${fmtNum(spend2)}',
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Metric conversions as jumps on a number line: jump by the
/// size of one unit at a time.
AnimatedExample _lineConvert(MathExercise ex) {
  final nums = _commaNumbers(ex.question);
  if (nums.isEmpty) return _linesAnimation(ex);
  final value = nums.first;
  final target = ex.answerValue;
  if (value == 0 || target == 0) return _linesAnimation(ex);
  final factor = target / value;
  if (factor <= 0) return _linesAnimation(ex);
  final points = <double>[0];
  var v = 0.0;
  while (v + factor < target - 0.001) {
    v += factor;
    points.add(v);
  }
  points.add(target);
  if (points.length > 12) return _linesAnimation(ex);
  final frames = <AnimFrame>[];
  for (var i = 0; i < points.length; i++) {
    frames.add(
      AnimFrame(
        caption: i == 0
            ? ex.steps.first
            : i == points.length - 1
                ? ex.steps.last
                : 'Jump ${i + 1}: ${fmtNum(points[i])}.',
        visual: NumberLineVisual(
          min: -factor * 0.2,
          max: target + factor * 0.2,
          points: [
            for (var j = 0; j <= i; j++)
              LinePoint(
                value: points[j],
                label: fmtNum(points[j]),
                highlighted: j == i && i > 0,
              ),
          ],
          arrowFrom: i > 0 ? points[i - 1] : null,
          arrowTo: i > 0 ? points[i] : null,
          arrowLabel: i > 0 ? '+${fmtNum(factor)}' : null,
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.numberLine, answer: ex.answer);
}

/// Unit rates by simplifying the division first: divide the top
/// and the bottom by the same number.
AnimatedExample _linesSimplifyDivide(MathExercise ex) {
  final nums = _commaNumbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final a = nums[0].toInt();
  final b = nums[1].toInt();
  if (b == 0) return _linesAnimation(ex);
  final g = gcd(a, b);
  final lines = [
    '${fmtInt(a)} ÷ ${fmtInt(b)}.',
    'Divide both by $g: ${a ~/ g} ÷ ${b ~/ g}.',
    '${a ~/ g} ÷ ${b ~/ g} = ${a ~/ b}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Saving goals by halving: half the money and half the weeks,
/// then divide.
AnimatedExample _linesHalve(MathExercise ex) {
  final m = RegExp(r'save \$(\d+) in (\d+) weeks').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final total = int.parse(m.group(1)!);
  final weeks = int.parse(m.group(2)!);
  if (total % 2 != 0 || weeks % 2 != 0) return _linesAnimation(ex);
  final lines = [
    'Half of \$$total is \$${total ~/ 2} and half of $weeks weeks is ${weeks ~/ 2} weeks.',
    '\$${total ~/ 2} ÷ ${weeks ~/ 2} = \$${total ~/ weeks}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Interest by finding 1% first: divide by 100, then multiply
/// by the rate.
AnimatedExample _linesPerHundred(MathExercise ex) {
  final m = RegExp(r'\$(\d+).*?(\d+)%').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final principal = int.parse(m.group(1)!);
  final rate = int.parse(m.group(2)!);
  final onePercent = principal / 100;
  final interest = onePercent * rate;
  final lines = [
    '1% of \$$principal is \$${fmtNum(onePercent)}.',
    '\$${fmtNum(onePercent)} × $rate = \$${fmtNum(interest)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Exchange rates by doubling: work out half the amount first,
/// then double it.
AnimatedExample _linesDoubleRate(MathExercise ex) {
  final m = RegExp(r'(\d+) US dollars').firstMatch(ex.question);
  final rateM = RegExp(r'= ([0-9.]+) Canadian').firstMatch(ex.question);
  if (m == null || rateM == null) return _linesAnimation(ex);
  final amount = int.parse(m.group(1)!);
  final rate = double.parse(rateM.group(1)!);
  if (amount % 2 != 0) return _linesAnimation(ex);
  final half = amount ~/ 2;
  final halfValue = half * rate;
  final total = amount * rate;
  final lines = [
    '$half × $rate = \$${fmtNum(halfValue)}.',
    '$amount is double $half, so \$${fmtNum(halfValue)} × 2 = \$${fmtNum(total)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Exchange rates the other way by guessing and checking:
/// try the answer and see if it matches.
AnimatedExample _linesGuessCheck(MathExercise ex) {
  final rateM = RegExp(r'= ([0-9.]+) Canadian').firstMatch(ex.question);
  if (rateM == null) return _linesAnimation(ex);
  final rate = double.parse(rateM.group(1)!);
  final answer = ex.answerValue;
  final check = answer * rate;
  final canadian = _commaNumbers(ex.question).last;
  final lines = [
    'Try \$${fmtNum(answer)}: ${fmtNum(answer)} × $rate = ${fmtNum(check)}.',
    'That matches \$${fmtNum(canadian)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A savings budget by totals: work out what she earns and
/// spends in all, then subtract.
AnimatedExample _linesTotalsRoute(MathExercise ex) {
  final m = RegExp(
    r'earns \$(\d+) a week\. She spends \$(\d+).*?(\d+) weeks',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final earn = int.parse(m.group(1)!);
  final spend = int.parse(m.group(2)!);
  final weeks = int.parse(m.group(3)!);
  final earned = earn * weeks;
  final spent = spend * weeks;
  final saved = earned - spent;
  final lines = [
    'In $weeks weeks she earns $weeks × \$$earn = \$$earned.',
    'In $weeks weeks she spends $weeks × \$$spend = \$$spent.',
    '\$$earned $minus \$$spent = \$$saved.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Comparing loan rates by finding 1% first: the difference in
/// rates is the difference in cost.
AnimatedExample _linesOnePercent(MathExercise ex) {
  final m = RegExp(
    r'Bank A charges (\d+)%.*?Bank B charges (\d+)%.*?\$(\d+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final rateA = int.parse(m.group(1)!);
  final rateB = int.parse(m.group(2)!);
  final principal = int.parse(m.group(3)!);
  final diff = (rateB - rateA).abs();
  final onePercent = principal ~/ 100;
  final lines = [
    '1% of \$$principal is \$$onePercent.',
    'Bank B charges $diff% more than Bank A.',
    '$diff × \$$onePercent = \$${diff * onePercent}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A percent on a number line: mark where the percent lands
/// between nothing and the whole.
AnimatedExample _linePercent(MathExercise ex) {
  final m = RegExp(r'(\d+)% of (\d+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final percent = int.parse(m.group(1)!);
  final total = int.parse(m.group(2)!);
  final amount = total * percent ~/ 100;
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: NumberLineVisual(
          min: -total * 0.05,
          max: total * 1.05,
          points: [
            const LinePoint(value: 0, label: '0'),
            LinePoint(value: total.toDouble(), label: '$total'),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: NumberLineVisual(
          min: -total * 0.05,
          max: total * 1.05,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(
              value: amount.toDouble(),
              label: '$percent% is $amount',
              highlighted: true,
            ),
            LinePoint(value: total.toDouble(), label: '$total', dim: true),
          ],
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: NumberLineVisual(
          min: -total * 0.05,
          max: total * 1.05,
          points: [
            const LinePoint(value: 0, label: '0', dim: true),
            LinePoint(
              value: amount.toDouble(),
              label: '$percent% is $amount',
              highlighted: true,
            ),
            LinePoint(value: total.toDouble(), label: '$total', dim: true),
          ],
        ),
      ),
    ],
    kind: AnimKind.numberLine,
    answer: ex.answer,
  );
}

/// Percent increase by building the percent from 10% parts.
AnimatedExample _linesPercentIncrease2(MathExercise ex) {
  final m = RegExp(
    r'Increase ([0-9.]+) by (\d+)%',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final base = double.parse(m.group(1)!);
  final percent = int.parse(m.group(2)!);
  if (percent != 25) return _linesAnimation(ex);
  final tenPercent = base / 10;
  final fivePercent = base / 20;
  final increase = base * percent / 100;
  final lines = [
    '10% of ${fmtNum(base)} is ${fmtNum(tenPercent)}.',
    '25% is 10% + 10% + 5% = ${fmtNum(tenPercent)} + ${fmtNum(tenPercent)} + ${fmtNum(fivePercent)} = ${fmtNum(increase)}.',
    '${fmtNum(base)} + ${fmtNum(increase)} = ${fmtNum(base + increase)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

// -----------------------------------------------------------------
// Second methods: statistics, probability and number theory
// -----------------------------------------------------------------

/// Equivalent ratios as dot groups: scale both parts by the
/// same number.
AnimatedExample _dotsRatio(MathExercise ex) {
  final ratio = RegExp(r'(\d+):(\d+)').firstMatch(ex.question);
  if (ratio == null) return _linesAnimation(ex);
  final a = int.parse(ratio.group(1)!);
  final b = int.parse(ratio.group(2)!);
  var mult = 2;
  final m = RegExp(r'by (\d+)').firstMatch(ex.steps.first);
  if (m != null) mult = int.parse(m.group(1)!);
  return AnimatedExample(
    frames: [
      AnimFrame(
        caption: ex.steps.first,
        visual: DotsVisual(
          groups: [
            DotsGroup(count: a, shaded: a, label: '$a red'),
            DotsGroup(count: b, shaded: 0, label: '$b blue'),
          ],
          countLabel: '$a:$b',
        ),
      ),
      AnimFrame(
        caption: ex.steps.length > 1 ? ex.steps[1] : ex.steps.last,
        visual: DotsVisual(
          groups: [
            DotsGroup(
              count: a * mult,
              shaded: a * mult,
              highlighted: true,
              label: '${a * mult} red',
            ),
            DotsGroup(count: b * mult, shaded: 0, label: '${b * mult} blue'),
          ],
          countLabel: '${a * mult}:${b * mult}',
        ),
      ),
      AnimFrame(
        caption: ex.steps.last,
        visual: DotsVisual(
          groups: [
            DotsGroup(
              count: a * mult,
              shaded: a * mult,
              highlighted: true,
              label: '${a * mult} red',
            ),
            DotsGroup(count: b * mult, shaded: 0, label: '${b * mult} blue'),
          ],
          countLabel: ex.answer,
        ),
      ),
    ],
    kind: AnimKind.dots,
    answer: ex.answer,
  );
}

/// Independent events by counting outcomes: how many outcomes
/// are there in all, and how many are the one wanted.
AnimatedExample _linesOutcomes(MathExercise ex) {
  final m = RegExp(r'heads and a (\d+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final wanted = m.group(1)!;
  final lines = [
    'A coin has 2 sides and a die has 6 sides.',
    '2 × 6 = 12 outcomes in all.',
    'Only 1 is heads and a $wanted, so the chance is ${ex.answer}.',
  ];
  return _customLines(lines, ex.answer);
}

/// Dependent events as fraction multiplication: the chance of
/// each draw in turn.
AnimatedExample _linesTreeFractions(MathExercise ex) {
  final m = RegExp(
    r'A bag has (\d+) red marbles and (\d+) blue marbles',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final red = int.parse(m.group(1)!);
  final blue = int.parse(m.group(2)!);
  final total = red + blue;
  final lines = [
    'First draw: $red/$total.',
    'Second draw: ${red - 1}/${total - 1}.',
    '$red/$total × ${red - 1}/${total - 1} = ${ex.answer}.',
  ];
  return _customLines(lines, ex.answer);
}

/// A mean that changes by working from the old total.
AnimatedExample _linesMeanChange(MathExercise ex) {
  final m = RegExp(
    r'mean of ([\d, ]+) is (\d+)\. What is the new mean if (\d+) is added',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final nums = m.group(1)!.split(',').map((s) => int.parse(s.trim())).toList();
  final oldTotal = nums.fold(0, (a, b) => a + b);
  final added = int.parse(m.group(3)!);
  final newTotal = oldTotal + added;
  final newCount = nums.length + 1;
  final lines = [
    'The old total is ${nums.join(' + ')} = $oldTotal.',
    'Add $added: $oldTotal + $added = $newTotal.',
    '$newTotal ÷ $newCount = ${fmtNum(newTotal / newCount)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// The median by crossing off from both ends until one number
/// is left.
AnimatedExample _linesMedianCrossOff(MathExercise ex) {
  final m = RegExp(
    r'median of these numbers\? ([\d, ]+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final nums = m.group(1)!.split(',').map((s) => int.parse(s.trim())).toList();
  final lines = <String>[];
  var left = 0;
  var right = nums.length - 1;
  while (right - left > 0) {
    lines.add('Cross off ${nums[left]} and ${nums[right]}.');
    left++;
    right--;
  }
  lines.add('${nums[left]} is left in the middle.');
  lines.add(ex.steps.last);
  return _customLines(lines, ex.answer);
}

/// The mean as a fair share: share the total out evenly.
AnimatedExample _linesFairShare(MathExercise ex) {
  final m = RegExp(r'mean of ([\d, ]+)\?').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final nums = m.group(1)!.split(',').map((s) => int.parse(s.trim())).toList();
  final total = nums.fold(0, (a, b) => a + b);
  if (total % nums.length != 0) return _linesAnimation(ex);
  final mean = total ~/ nums.length;
  final lines = [
    'The total is $total.',
    'Share $total into ${nums.length} equal piles.',
    'Each pile has $mean, so the mean is $mean.',
  ];
  return _customLines(lines, ex.answer);
}

/// Greatest common factor from prime factors: break both
/// numbers into primes and multiply the shared ones.
AnimatedExample _linesPrimeFactorsGCF(MathExercise ex) {
  final m = RegExp(
    r'greatest common factor of (\d+) and (\d+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final a = int.parse(m.group(1)!);
  final b = int.parse(m.group(2)!);
  final fa = _primeFactors(a);
  final fb = _primeFactors(b);
  final shared = <int>[];
  final remaining = [...fb];
  for (final p in fa) {
    if (remaining.remove(p)) shared.add(p);
  }
  final product = shared.fold(1, (x, y) => x * y);
  final lines = [
    '$a = ${fa.join(' × ')}.',
    '$b = ${fb.join(' × ')}.',
    'Shared primes: ${shared.join(' × ')} = $product.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Divisibility by checking with division: divide and see if
/// anything is left over.
AnimatedExample _linesDivisibilityCheck(MathExercise ex) {
  final m = RegExp(r'divisible by (\d+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final divisor = int.parse(m.group(1)!);
  final value = ex.answerValue.toInt();
  final q = value ~/ divisor;
  final lines = [
    '$value ÷ $divisor = $q.',
    '$q × $divisor = ${q * divisor}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Prime factorization by splitting into a different pair first.
AnimatedExample _linesFactorTree(MathExercise ex) {
  final m = RegExp(
    r'Write (\d+) as a product of prime numbers',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final n = int.parse(m.group(1)!);
  var a = 0;
  var b = 0;
  for (var i = 2; i * i <= n; i++) {
    if (n % i == 0) {
      final j = n ~/ i;
      if (_isComposite(i) && _isComposite(j)) {
        a = i;
        b = j;
        break;
      }
    }
  }
  if (a == 0) return _linesAnimation(ex);
  final fa = _primeFactors(a);
  final fb = _primeFactors(b);
  final all = [..._primeFactors(n)]..sort();
  final lines = [
    '$n = $a × $b.',
    '$a = ${fa.join(' × ')} and $b = ${fb.join(' × ')}.',
    '$n = ${all.join(' × ')}.',
  ];
  return _customLines(lines, ex.answer);
}

/// Comparing mixed numbers by turning each one into a decimal
/// first.
AnimatedExample _linesConversion(MathExercise ex) {
  final m = RegExp(r'\? (.+)$').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final tokens = m.group(1)!.split(', ');
  if (tokens.length < 2) return _linesAnimation(ex);
  double toDouble(String token) {
    final t = token.trim().replaceAll(minus, '-');
    if (t.contains('/')) {
      final parts = t.split('/');
      return int.parse(parts[0]) / int.parse(parts[1]);
    }
    return double.parse(t);
  }

  final values = tokens.map(toDouble).toList();
  final decimals = values.map(fmtNum).toList();
  final order = List<int>.generate(values.length, (i) => i);
  final largest = ex.question.contains('largest');
  order.sort(
    (a, b) => largest
        ? values[b].compareTo(values[a])
        : values[a].compareTo(values[b]),
  );
  final ordered = order.map((i) => tokens[i].trim()).join(', ');
  final lines = [
    'Turn each one into a decimal: ${decimals.join(', ')}.',
    'In order from ${largest ? 'largest' : 'smallest'}: $ordered.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Perimeter by doubling: opposite sides are equal, so double
/// the length plus the width.
AnimatedExample _linesPerimeter(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final length = nums[0].toInt();
  final width = nums[1].toInt();
  final lines = [
    'Opposite sides are equal.',
    '2 × ($length + $width) = ${2 * (length + width)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Area of a trapezoid by doubling it: two trapezoids make a
/// parallelogram.
AnimatedExample _linesTrapezoid(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 3) return _linesAnimation(ex);
  final b1 = nums[0].toInt();
  final b2 = nums[1].toInt();
  final h = nums[2].toInt();
  final area = (b1 + b2) * h ~/ 2;
  final lines = [
    'Put two trapezoids together to make a parallelogram.',
    '($b1 + $b2) × $h = ${(b1 + b2) * h}.',
    'Half of ${(b1 + b2) * h} is $area.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Volume of a rectangular prism by layers: one layer at a time.
AnimatedExample _linesVolumeLayers(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 3) return _linesAnimation(ex);
  final l = nums[0].toInt();
  final w = nums[1].toInt();
  final h = nums[2].toInt();
  final layer = l * w;
  final lines = [
    'One layer is $l × $w = $layer cubes.',
    'There are $h layers.',
    '$h × $layer = ${h * layer}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Surface area by adding all six faces one at a time.
AnimatedExample _linesSurfaceAreaFaces(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 3) return _linesAnimation(ex);
  final l = nums[0].toInt();
  final w = nums[1].toInt();
  final h = nums[2].toInt();
  final front = l * w;
  final top = l * h;
  final side = w * h;
  final lines = [
    'Front and back: $front + $front = ${2 * front}.',
    'Top and bottom: $top + $top = ${2 * top}.',
    'Sides: $side + $side = ${2 * side}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

// -----------------------------------------------------------------
// Second methods: shapes and graphs, as working lines
// -----------------------------------------------------------------

/// Angles in a triangle by adding first: the two known angles
/// are added, then taken from 180.
AnimatedExample _linesAnglesTriangle(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final a1 = nums[0].toInt();
  final a2 = nums[1].toInt();
  final a3 = 180 - a1 - a2;
  final lines = [
    'The angles in a triangle add to 180.',
    '$a1 + $a2 = ${a1 + a2}.',
    '180 $minus ${a1 + a2} = $a3.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Area of a rectangle or a parallelogram as a formula: length
/// times width, or base times height.
AnimatedExample _linesAreaFormula(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 2) return _linesAnimation(ex);
  final l = nums[0].toInt();
  final w = nums[1].toInt();
  final isParallelogram = ex.question.contains('parallelogram');
  final lines = [
    isParallelogram ? 'Area = base × height.' : 'Area = length × width.',
    '$l × $w = ${l * w}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A point moving on a grid, one move at a time: right or left
/// changes the first number, up or down changes the second.
AnimatedExample _linesPointMove(MathExercise ex) {
  final startM = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)')
      .firstMatch(ex.question);
  final target = _targetPoint(ex);
  if (startM == null || target == null) return _linesAnimation(ex);
  final startX = _num(startM.group(1)!)!.toInt();
  final startY = _num(startM.group(2)!)!.toInt();
  final moves = <({String dir, int amount, String axis})>[];
  for (final m in RegExp(
    r'(\d+) (?:squares? to the )?(right|left|up|down)',
  ).allMatches(ex.question)) {
    moves.add((
      dir: m.group(2)!,
      amount: int.parse(m.group(1)!),
      axis: m.group(2) == 'right' || m.group(2) == 'left' ? 'x' : 'y',
    ));
  }
  if (moves.isEmpty) return _linesAnimation(ex);
  final lines = <String>['Start at ($startX, $startY).'];
  var x = startX;
  var y = startY;
  for (final move in moves) {
    if (move.axis == 'x') {
      final before = x;
      x = move.dir == 'right' ? x + move.amount : x - move.amount;
      lines.add(
        'Move ${move.amount} ${move.dir}: $before ${move.dir == 'right' ? '+' : minus} ${move.amount} = $x, so the first number is $x.',
      );
    } else {
      final before = y;
      y = move.dir == 'up' ? y + move.amount : y - move.amount;
      lines.add(
        'Move ${move.amount} ${move.dir}: $before ${move.dir == 'up' ? '+' : minus} ${move.amount} = $y, so the second number is $y.',
      );
    }
  }
  lines.add(ex.steps.last);
  return _customLines(lines, ex.answer);
}

/// A bar graph by listing each bar: read every bar, then pick
/// the one asked about.
AnimatedExample _linesBarGraph(MathExercise ex) {
  final data = _barGraphValues(ex.question);
  if (data == null) return _linesAnimation(ex);
  final values = data.$1;
  final labels = data.$2;
  final lines = <String>[
    for (var i = 0; i < values.length; i++)
      '${labels[i]} read ${values[i].toInt()} books.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A broken line graph by listing each day: read every point,
/// then pick the warmest.
AnimatedExample _linesLineGraph(MathExercise ex) {
  final data = _lineGraphValues(ex.question);
  if (data == null) return _linesAnimation(ex);
  final values = data.$1;
  final labels = data.$2;
  final lines = <String>[
    for (var i = 0; i < values.length; i++)
      '${labels[i]}: ${values[i].toInt()}°C.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A circle graph by listing each part: read every percent,
/// then pick the one asked about.
AnimatedExample _linesPieValues(MathExercise ex) {
  final data = _pieValues(ex.question);
  if (data == null) return _linesAnimation(ex);
  final values = data.$1;
  final labels = data.$2;
  final lines = <String>[
    for (var i = 0; i < values.length; i++)
      '${values[i].toInt()}% ${labels[i]}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Complementary and supplementary angles by taking the known
/// angle from 90 or 180.
AnimatedExample _linesAnglesPair(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.isEmpty) return _linesAnimation(ex);
  final known = nums.last.toInt();
  final isComplementary = ex.question.contains('omplementary');
  final total = isComplementary ? 90 : 180;
  final lines = [
    isComplementary
        ? 'Complementary angles add to 90.'
        : 'Supplementary angles add to 180.',
    '$total $minus $known = ${total - known}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A missing angle in a quadrilateral by adding the three
/// known angles, then taking them from 360.
AnimatedExample _linesQuadrilateral(MathExercise ex) {
  final nums = _numbers(ex.question);
  if (nums.length < 3) return _linesAnimation(ex);
  final a = nums[0].toInt();
  final b = nums[1].toInt();
  final c = nums[2].toInt();
  final sum = a + b + c;
  final lines = [
    'The angles in a quadrilateral add to 360.',
    '$a + $b + $c = $sum.',
    '360 $minus $sum = ${360 - sum}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Area of a circle by working out the base first: pi times
/// radius times radius.
AnimatedExample _linesCircleArea(MathExercise ex) {
  final m = RegExp(r'radius of ([0-9.]+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final r = double.parse(m.group(1)!);
  final area = 3.14 * r * r;
  final lines = [
    'Area = π × radius × radius.',
    '3.14 × ${fmtNum(r)} × ${fmtNum(r)} = ${fmtNum(area)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Circumference of a circle as pi times the diameter, with
/// the diameter worked out from the radius first.
AnimatedExample _linesCircumference(MathExercise ex) {
  final m = RegExp(r'radius of ([0-9.]+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final r = double.parse(m.group(1)!);
  final d = 2 * r;
  final lines = [
    'The diameter is 2 × ${fmtNum(r)} = ${fmtNum(d)}.',
    'Circumference = π × diameter.',
    '3.14 × ${fmtNum(d)} = ${fmtNum(3.14 * d)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Volume of a cylinder by working out the base first, then
/// multiplying by the height.
AnimatedExample _linesCylinderVolume(MathExercise ex) {
  final m = RegExp(
    r'radius of ([0-9.]+).*?height of ([0-9.]+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final r = double.parse(m.group(1)!);
  final h = double.parse(m.group(2)!);
  final base = 3.14 * r * r;
  final lines = [
    'Volume = area of the base × height.',
    'Base: 3.14 × ${fmtNum(r)} × ${fmtNum(r)} = ${fmtNum(base)}.',
    '${fmtNum(base)} × ${fmtNum(h)} = ${fmtNum(base * h)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Surface area of a cylinder from its net: two circles and
/// one rectangle.
AnimatedExample _linesCylinderSurface(MathExercise ex) {
  final m = RegExp(
    r'radius of ([0-9.]+).*?height of ([0-9.]+)',
  ).firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final r = double.parse(m.group(1)!);
  final h = double.parse(m.group(2)!);
  final circles = 2 * 3.14 * r * r;
  final rectangle = 2 * 3.14 * r * h;
  final lines = [
    'Two circles: 2 × 3.14 × ${fmtNum(r)} × ${fmtNum(r)} = ${fmtNum(circles)}.',
    'Rectangle: 2 × 3.14 × ${fmtNum(r)} × ${fmtNum(h)} = ${fmtNum(rectangle)}.',
    '${fmtNum(circles)} + ${fmtNum(rectangle)} = ${fmtNum(circles + rectangle)}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Scale by reading what one centimetre stands for, then
/// multiplying, or by multiplying by the scale factor.
AnimatedExample _linesScale(MathExercise ex) {
  final factorM = RegExp(
    r'(\d+) cm wide.*?scale factor of (\d+)',
  ).firstMatch(ex.question);
  if (factorM != null) {
    final length = int.parse(factorM.group(1)!);
    final factor = int.parse(factorM.group(2)!);
    final lines = [
      'The scale factor is $factor.',
      'Multiply the width by $factor: $length × $factor = ${length * factor} cm.',
      ex.steps.last,
    ];
    return _customLines(lines, ex.answer);
  }
  final m = RegExp(r'(\d+) cm.*?scale is 1:(\d+)').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final length = int.parse(m.group(1)!);
  final scale = int.parse(m.group(2)!);
  final lines = [
    'The scale 1:$scale means 1 cm stands for $scale cm.',
    '$length × $scale = ${length * scale} cm.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// Exponents as groups of dots: 9 groups of 9.
AnimatedExample _dotsExponent(MathExercise ex) {
  final m = RegExp(r'What is ([0-9]+)²\?').firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final base = int.parse(m.group(1)!);
  if (base > 12) return _linesAnimation(ex);
  final frames = <AnimFrame>[];
  frames.add(
    AnimFrame(
      caption: ex.steps.first,
      visual: DotsVisual(
        groups: const [],
        countLabel: '$base groups of $base',
      ),
    ),
  );
  for (var g = 1; g <= base; g++) {
    frames.add(
      AnimFrame(
        caption: g == base
            ? ex.steps.last
            : 'Group $g: ${g * base} in all.',
        visual: DotsVisual(
          groups: [
            for (var i = 0; i < g; i++)
              DotsGroup(
                count: base,
                shaded: base,
                highlighted: i == g - 1,
                label: 'Group ${i + 1}',
              ),
          ],
          countLabel: '${g * base} in all',
        ),
      ),
    );
  }
  return AnimatedExample(frames: frames, kind: AnimKind.dots, answer: ex.answer);
}

/// Finding a point on a grid by reading each number in turn:
/// the first tells how far across, the second how far up.
AnimatedExample _linesFindPoint(MathExercise ex) {
  final m = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)')
      .firstMatch(ex.question);
  if (m == null) return _linesAnimation(ex);
  final x = _num(m.group(1)!)!.toInt();
  final y = _num(m.group(2)!)!.toInt();
  final lines = <String>[
    'The first number tells how far across.',
    x >= 0 ? 'Go across $x.' : 'Go across $x, which is ${-x} to the left of 0.',
    'The second number tells how far up.',
    y >= 0 ? 'Go up $y.' : 'Go down ${-y}.',
    ex.steps.last,
  ];
  return _customLines(lines, ex.answer);
}

/// A flip on a grid: flipping over an axis changes the sign
/// of one number and leaves the other alone.
AnimatedExample _linesFlip(MathExercise ex) {
  final axisM = RegExp(r'flipped over the (x|y) axis').firstMatch(ex.question);
  final startM = RegExp(r'\(([−\-]?[0-9]+),\s*([−\-]?[0-9]+)\)')
      .firstMatch(ex.question);
  final target = _targetPoint(ex);
  if (axisM == null || startM == null || target == null) {
    return _linesAnimation(ex);
  }
  final axis = axisM.group(1)!;
  final x = _num(startM.group(1)!)!.toInt();
  final y = _num(startM.group(2)!)!.toInt();
  final newX = target.$1.toInt();
  final newY = target.$2.toInt();
  final lines = axis == 'y'
      ? [
          'A flip over the y axis changes the sign of x.',
          '$x becomes $newX, and y stays $y.',
          ex.steps.last,
        ]
      : [
          'A flip over the x axis changes the sign of y.',
          '$y becomes $newY, and x stays $x.',
          ex.steps.last,
        ];
  return _customLines(lines, ex.answer);
}
