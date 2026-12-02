// Topic search across every grade, strand, and word problem
// topic, so Cobus can type what his teacher names and jump
// straight to it. The matching lives here, away from the
// widgets, so it can be tested on its own.
//
// How matching works, in plain words:
// - The search text is split into words. Every word must match.
// - Words are compared without case, and partial words count,
//   so "frac" finds fraction topics.
// - Common maths words are folded together, so "times" and
//   "multiply" find multiplication topics, and "money" finds
//   the Money strand.
// - Each topic also carries extra keywords for words a teacher
//   might use that are not in the topic name, such as "chance"
//   for probability and "bedmas" for order of operations.
// - Results are ranked with title matches first, then by
//   grade, then by name.

import 'content/all.dart';
import 'content/lessons.dart';
import 'models.dart';

/// One searchable topic: a lesson topic with drills, or a word
/// problem topic.
class TopicEntry {
  final GradeLevel grade;
  final Strand strand;
  final String topic;

  /// True when this entry opens the word problem screen instead
  /// of a lesson.
  final bool isWordProblem;

  /// How many questions the topic has, for the result subtitle.
  final int count;

  /// Normalized words from the topic name. These rank higher.
  final Set<String> titleWords;

  /// Normalized words from the strand, the grade, and the
  /// keyword lists.
  final Set<String> otherWords;

  const TopicEntry({
    required this.grade,
    required this.strand,
    required this.topic,
    required this.isWordProblem,
    required this.count,
    required this.titleWords,
    required this.otherWords,
  });

  /// The line under the topic name in search results.
  String get subtitle {
    if (isWordProblem) {
      return '${grade.label} • Word Problems • '
          '$count problem${count == 1 ? '' : 's'}';
    }
    return '${grade.label} • ${strand.label} • '
        '$count question${count == 1 ? '' : 's'}';
  }
}

/// Words that mean the same thing in maths class, folded to one
/// shared form on both sides of the comparison.
const Map<String, String> _folded = {
  'multiplication': 'multipl',
  'multiplying': 'multipl',
  'multiply': 'multipl',
  'multiplied': 'multipl',
  'times': 'multipl',
  'product': 'multipl',
  'division': 'divid',
  'dividing': 'divid',
  'divide': 'divid',
  'divided': 'divid',
  'quotient': 'divid',
  'sharing': 'divid',
  'shared': 'divid',
  'addition': 'add',
  'adding': 'add',
  'plus': 'add',
  'sum': 'add',
  'subtraction': 'subtract',
  'subtracting': 'subtract',
  'subtract': 'subtract',
  'difference': 'subtract',
  'fractions': 'fraction',
  'decimals': 'decimal',
  'percentages': 'percent',
  'percentage': 'percent',
  'percents': 'percent',
  'integers': 'integer',
  'ratios': 'ratio',
  'rates': 'rate',
  'angles': 'angle',
  'graphs': 'graph',
  'charts': 'graph',
  'chart': 'graph',
  'patterns': 'pattern',
  'equations': 'equation',
  'stories': 'story',
  'problems': 'problem',
  'shapes': 'shape',
  'numbers': 'number',
  'budgets': 'budget',
  'loans': 'loan',
  'savings': 'saving',
  'save': 'saving',
  'events': 'event',
  'transformations': 'transformation',
  'coordinates': 'coordinate',
  'quadrants': 'quadrant',
  'exponents': 'exponent',
  'factors': 'factor',
  'multiples': 'multiple',
  'equivalents': 'equivalent',
  'inequalities': 'inequality',
  'expressions': 'expression',
  'tenths': 'tenth',
  'hundredths': 'hundredth',
  'digits': 'digit',
  'circles': 'circle',
  'cylinders': 'cylinder',
  'prisms': 'prism',
  'triangles': 'triangle',
  'quadrilaterals': 'quadrilateral',
  'conversions': 'conversion',
  'convert': 'conversion',
  'converting': 'conversion',
  'chance': 'probability',
  'chances': 'probability',
  'likely': 'probability',
  'likelihood': 'probability',
  'average': 'mean',
  'averages': 'mean',
  'dollars': 'money',
  'dollar': 'money',
  'cents': 'money',
  'cent': 'money',
  'financial': 'money',
  'finance': 'money',
  'bedmas': 'operations',
  'pemdas': 'operations',
};

/// Extra words for each strand, beyond its label.
const Map<Strand, String> _strandKeywords = {
  Strand.number:
      'number numbers whole fractions decimals percents integers',
  Strand.algebra: 'algebra patterns equations variables solve',
  Strand.data: 'data graphs charts probability average statistics',
  Strand.spatial: 'space shape geometry angles area volume measurement',
  Strand.financial:
      'money dollars financial finance budget saving interest cost price tax loans',
};

/// Extra keywords by topic name, for teacher words that are not
/// in the name itself. Topic names repeat across grades, so one
/// entry covers every grade with that name.
const Map<String, String> _topicKeywords = {
  'Adding 4 digit numbers': 'addition plus sum column regrouping carry',
  'Subtracting 4 digit numbers':
      'subtraction minus take away difference borrow regrouping',
  'Multiplication facts': 'times tables multiply',
  'Division facts': 'divide sharing times tables',
  'Multiplying 2 digit numbers': 'multiply times product',
  'Dividing 3 digit numbers': 'long division divide quotient',
  'Multiplying 3 digit numbers':
      'long multiplication multiply times product three digit big',
  'Multiplying 4 digit numbers':
      'long multiplication multiply times product four digit big',
  'Long division': 'divide quotient remainder big two digit divisor',
  'Adding decimals': 'plus money',
  'Subtracting decimals': 'minus take away',
  'Multiplying decimals': 'times',
  'Dividing decimals': 'divide',
  'Multiplying by tenths': 'decimal shift place value',
  'Dividing by decimal tenths': 'decimal shift place value',
  'Multiplying and dividing decimals': 'times divide',
  'Fractions with like denominators': 'same denominator add subtract',
  'Fractions with unlike denominators': 'different denominators add subtract',
  'Equivalent fractions': 'same value simplify',
  'Comparing fractions': 'greater less order bigger smaller',
  'Fractions of a set': 'part of a group share',
  'Multiplying and dividing by unit fractions': 'unit fraction',
  'Dividing by a fraction': 'reciprocal invert flip',
  'Dividing fractions': 'reciprocal invert flip',
  'Multiplying fractions': 'of',
  'Multiplying fractions by a whole number': 'of',
  'Fraction of a whole number': 'of',
  'Tenths and hundredths': 'decimals place value',
  'Comparing and ordering decimals': 'greater less order bigger smaller',
  'Rounding decimals': 'round nearest estimate',
  'Comparing whole numbers': 'place value greater less order',
  'Whole numbers to 1,000,000': 'place value millions reading numbers',
  'Whole numbers to 1 billion': 'place value billions reading numbers',
  'Divisibility rules': 'divisible factors',
  'Prime factorization': 'prime factors factor tree',
  'Factors and multiples': 'prime divisible',
  'Exponents and square roots': 'power powers squared',
  'Percentages': 'percent of a number discount',
  'Mental math percents': 'percent tips discount',
  'Percent increase and decrease': 'discount sale tax',
  'Fractions, decimals, and percents': 'convert conversion',
  'Common equivalents': 'convert conversion fractions decimals percents',
  'Numbers between two amounts': 'decimals fractions between',
  'Adding integers': 'negative positive number line',
  'Subtracting integers': 'negative positive take away',
  'Adding and subtracting integers': 'negative positive number line',
  'Multiplying integers': 'negative positive',
  'Dividing integers': 'negative positive',
  'Comparing integers, decimals, and fractions': 'order rational',
  'Comparing and ordering rational numbers':
      'integers fractions decimals order',
  'Equivalent ratios and rates': 'proportion',
  'Ratios': 'proportion',
  'Unit rates': 'per each price per',
  'Proportional relationships': 'ratio proportion scale',
  'Number patterns': 'sequence growing',
  'Growing patterns': 'sequence',
  'Pattern rules with equations': 'algebra sequence',
  'Patterns with integers': 'sequence',
  'One step equations': 'solve x algebra',
  'Two step equations': 'solve x algebra',
  'Equations with x on both sides': 'solve x algebra',
  'Evaluating expressions': 'substitute algebra variables',
  'Combining like terms': 'algebra simplify variables',
  'Inequalities': 'greater than less than algebra',
  'Order of operations': 'bedmas pemdas brackets',
  'Reading a bar graph': 'chart data',
  'Reading a broken line graph': 'chart line graph data',
  'Reading a circle graph': 'pie chart chart data',
  'Mean, median, and mode': 'average middle most common',
  'Mean average': 'average',
  'Median and mode': 'average middle most common',
  'Mean, median, and mode changes': 'average',
  'Probability': 'chance likely',
  'Probability as a fraction, decimal, or percent': 'chance likely',
  'Independent events': 'probability chance',
  'Dependent events': 'probability chance',
  'Angles in a triangle': 'degrees 180',
  'Complementary and supplementary angles': 'degrees 90 180',
  'Area of a rectangle': 'length width',
  'Perimeter': 'around fence distance around',
  'Area of a parallelogram': 'base height',
  'Area of a trapezoid': 'base height',
  'Surface area of a rectangular prism': 'net faces box',
  'Volume of a rectangular prism': 'length width height box',
  'Area of a circle': 'radius diameter pi',
  'Circumference of a circle': 'perimeter radius diameter pi around',
  'Volume of a cylinder': 'radius',
  'Surface area of a cylinder': 'radius net',
  'Volume and capacity': 'litres millilitres ml',
  'Metric conversions': 'convert units metres centimetres litres grams kg cm mm',
  'Quadrilaterals': 'square rectangle parallelogram trapezoid rhombus four sides',
  'Coordinate grid': 'points plane x y',
  'Coordinate grid in four quadrants': 'points negative quadrants x y',
  'Slides, flips, and turns': 'transformations translation reflection rotation',
  'Transformations': 'slides flips turns translation reflection rotation',
  'Transformations on a coordinate grid': 'slides flips turns points',
  'Scale and dilations': 'scale factor bigger smaller similar',
  'Best value': 'unit price cheaper deal',
  'Budgets': 'spending plan money',
  'Cost with tax': 'hst tax total',
  'Simple interest': 'interest bank',
  'Saving goals': 'save savings money',
  'Budgets for savings goals': 'save budget money',
  'Interest on savings and loans': 'bank borrow',
  'Comparing loan rates': 'borrow interest bank',
  'Exchange rates': 'currency dollars us canadian',
  'Exchange rates, Canadian to US': 'currency us dollars',
};

/// Split text into normalized words. Anything that is not a
/// letter or a digit separates words, so "1,000,000" becomes
/// the words 1, 000, and 000, and "Mean, median, and mode"
/// becomes mean, median, and, mode.
List<String> _words(String text) {
  final out = <String>[];
  final buffer = StringBuffer();
  void flush() {
    if (buffer.isEmpty) return;
    final word = buffer.toString();
    out.add(_folded[word] ?? word);
    buffer.clear();
  }

  for (final rune in text.toLowerCase().runes) {
    final isLetter = rune >= 0x61 && rune <= 0x7A;
    final isDigit = rune >= 0x30 && rune <= 0x39;
    if (isLetter || isDigit) {
      buffer.writeCharCode(rune);
    } else {
      flush();
    }
  }
  flush();
  return out;
}

/// One query word against one searchable word. Partial words
/// count either way, so "frac" matches "fraction" and
/// "fractions" matches "fraction". Single letters and digits
/// must match exactly, so "6" means grade 6 and nothing else.
bool _wordMatches(String queryWord, String word) {
  if (queryWord.length < 2 || word.length < 2) {
    return queryWord == word;
  }
  return word.startsWith(queryWord) || queryWord.startsWith(word);
}

/// Every searchable topic: the 114 lesson topics plus the word
/// problem topics, each with its grade, strand, and question
/// count.
List<TopicEntry> allTopicEntries() {
  final entries = <TopicEntry>[];

  TopicEntry build(
    GradeLevel grade,
    Strand strand,
    String topic,
    bool isWordProblem,
    int count,
  ) {
    final other = <String>{
      ..._words(strand.label),
      ..._words(_strandKeywords[strand]!),
      ..._words('grade ${grade.number}'),
      ..._words(_topicKeywords[topic] ?? ''),
      if (isWordProblem) ..._words('word problems story'),
    };
    return TopicEntry(
      grade: grade,
      strand: strand,
      topic: topic,
      isWordProblem: isWordProblem,
      count: count,
      titleWords: _words(topic).toSet(),
      otherWords: other,
    );
  }

  for (final lesson in allLessons) {
    final count = exercisesFor(lesson.grade, lesson.strand)
        .where((e) => e.isDrill && e.topic == lesson.topic)
        .length;
    entries.add(
      build(lesson.grade, lesson.strand, lesson.topic, false, count),
    );
  }

  final seenWordTopics = <String>{};
  for (final e in allExercises.where((e) => !e.isDrill)) {
    final key = '${e.grade.number}|${e.topic}';
    if (!seenWordTopics.add(key)) continue;
    final count = allExercises
        .where((w) => !w.isDrill && w.grade == e.grade && w.topic == e.topic)
        .length;
    entries.add(build(e.grade, e.strand, e.topic, true, count));
  }

  return entries;
}

/// Search all topics for [query]. Returns matching entries
/// ranked with title matches first, then by grade, then by
/// name. An empty query returns an empty list.
List<TopicEntry> searchTopics(String query, [List<TopicEntry>? entries]) {
  final queryWords = _words(query);
  if (queryWords.isEmpty) return const [];
  final pool = entries ?? allTopicEntries();
  final phrase = queryWords.join(' ');

  final scored = <(TopicEntry, int)>[];
  for (final entry in pool) {
    var score = 0;
    var matched = true;
    for (final queryWord in queryWords) {
      if (entry.titleWords.any((w) => _wordMatches(queryWord, w))) {
        score += 2;
      } else if (entry.otherWords.any((w) => _wordMatches(queryWord, w))) {
        score += 1;
      } else {
        matched = false;
        break;
      }
    }
    if (!matched) continue;
    if (entry.titleWords.join(' ').contains(phrase)) score += 5;
    scored.add((entry, score));
  }

  scored.sort((a, b) {
    final byScore = b.$2.compareTo(a.$2);
    if (byScore != 0) return byScore;
    final byGrade = a.$1.grade.number.compareTo(b.$1.grade.number);
    if (byGrade != 0) return byGrade;
    return a.$1.topic.compareTo(b.$1.topic);
  });
  return [for (final s in scored) s.$1];
}
