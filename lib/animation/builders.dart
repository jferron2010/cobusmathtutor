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
    final anim = buildAnimation(ex);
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
  return out;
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
  final total = nums.first.toInt();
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
