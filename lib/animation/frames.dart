// Data model for animated worked examples. A worked example is
// a short sequence of frames, like a video. Each frame has a
// caption and one visual. The player steps through the frames
// with play, pause, step back, step forward and restart.
// All user facing text avoids dashes, per the family rule.

/// The kind of visual a frame shows, for reporting coverage.
enum AnimKind { column, bars, numberLine, tiles, dots, grid, lines, shape }

/// One cell in a column layout: a single character with a style.
enum CellStyle { normal, highlight, carry, dim }

class AnimCell {
  final String ch;
  final CellStyle style;

  const AnimCell(this.ch, [this.style = CellStyle.normal]);
}

/// Column arithmetic the way it looks on paper: digits lined up
/// in columns, an operator on the left of the second row, a line
/// under it, and the answer appearing column by column. Rows are
/// lists of cells, left to right. A row of carry digits sits on
/// top when a column carries or borrows. [underlineAfter] is the
/// row index to draw a line under, or -1 for no line.
/// [underlineAfter2] is a second line, for partial products.
/// [underlineRows] is a list of rows to draw a line under, for
/// working with more than two steps, such as long division.
/// [highlightCol] is the column being worked, or -1 for none.
/// [note] is a small line under the column, such as a running
/// count for division.
class ColumnVisual {
  final List<List<AnimCell>> rows;
  final int underlineAfter;
  final int underlineAfter2;
  final List<int> underlineRows;
  final int highlightCol;
  final String? note;

  const ColumnVisual({
    required this.rows,
    this.underlineAfter = -1,
    this.underlineAfter2 = -1,
    this.underlineRows = const [],
    this.highlightCol = -1,
    this.note,
  });
}

/// One horizontal bar split into equal parts, some shaded.
class BarSpec {
  final int segments;
  final int shaded;
  final int secondShaded;
  final String label;
  final bool highlighted;

  const BarSpec({
    required this.segments,
    required this.shaded,
    this.secondShaded = 0,
    this.label = '',
    this.highlighted = false,
  });
}

/// Fraction bars, percent bars and ratio part bars.
class BarsVisual {
  final List<BarSpec> bars;
  final String? resultLabel;

  const BarsVisual({required this.bars, this.resultLabel});
}

/// One marked point on a number line.
class LinePoint {
  final double value;
  final String label;
  final bool highlighted;
  final bool dim;

  const LinePoint({
    required this.value,
    required this.label,
    this.highlighted = false,
    this.dim = false,
  });
}

/// A number line with marked points and an optional jump arrow.
class NumberLineVisual {
  final double min;
  final double max;
  final List<LinePoint> points;
  final double? arrowFrom;
  final double? arrowTo;
  final String? arrowLabel;

  const NumberLineVisual({
    required this.min,
    required this.max,
    required this.points,
    this.arrowFrom,
    this.arrowTo,
    this.arrowLabel,
  });
}

/// One tile in a row of numbers, such as a pattern or a list of
/// factors. [state] is normal, highlight, dim or crossed.
enum TileState { normal, highlight, dim, crossed }

class TileSpec {
  final String label;
  final TileState state;

  const TileSpec(this.label, [this.state = TileState.normal]);
}

/// Rows of number tiles, for patterns, factors, means and medians.
class TilesVisual {
  final List<List<TileSpec>> rows;
  final String? runningTotal;

  const TilesVisual({required this.rows, this.runningTotal});
}

/// One group of dots, such as a group in multiplication facts or
/// the marbles in a probability bag. The first [shaded] dots are
/// coloured, the rest are plain.
class DotsGroup {
  final int count;
  final int shaded;
  final bool highlighted;
  final bool dim;
  final String label;

  const DotsGroup({
    required this.count,
    this.shaded = 0,
    this.highlighted = false,
    this.dim = false,
    this.label = '',
  });
}

/// Groups of dots, for multiplication and division facts,
/// fractions of a set, and probability bags.
class DotsVisual {
  final List<DotsGroup> groups;
  final String? countLabel;

  const DotsVisual({required this.groups, this.countLabel});
}

/// How one cell of a grid is shaded: empty, in a shaded column,
/// in a shaded row, in both, highlighted, or dimmed.
enum GridCellState { empty, col, row, both, highlight, dim }

/// A grid of squares, for area models, fraction multiplication,
/// exponents and area of a rectangle. [cellSize] is the side of
/// one square in logical pixels, smaller when the grid is wide.
class GridVisual {
  final int rows;
  final int cols;
  final List<List<GridCellState>> cells;
  final String? colLabel;
  final String? rowLabel;
  final double cellSize;

  const GridVisual({
    required this.rows,
    required this.cols,
    required this.cells,
    this.colLabel,
    this.rowLabel,
    this.cellSize = 24,
  });
}

/// Lines of working revealed one at a time, the way working
/// appears on paper. [lines] holds only the lines shown so far.
/// [highlightLine] is the line just added, or -1 for none.
class LinesVisual {
  final List<String> lines;
  final int highlightLine;

  const LinesVisual({required this.lines, this.highlightLine = -1});
}

/// A drawn diagram: rectangles, triangles, circles, cylinders,
/// coordinate grids, bar charts, line charts and pie charts.
/// The painter reads [kind] plus the dimensions and labels.
/// [a], [b] and [c] are the dimensions, [values] and
/// [valueLabels] are chart data, [px] and [py] are a point on a
/// grid, [qx] and [qy] a second point, [highlight] is the index
/// of the part being worked, and [stage] is the reveal stage.
class ShapeVisual {
  final String kind;
  final double a;
  final double b;
  final double c;
  final String labelA;
  final String labelB;
  final String labelC;
  final List<double> values;
  final List<String> valueLabels;
  final int highlight;
  final int stage;
  final double px;
  final double py;
  final double qx;
  final double qy;

  const ShapeVisual({
    required this.kind,
    this.a = 0,
    this.b = 0,
    this.c = 0,
    this.labelA = '',
    this.labelB = '',
    this.labelC = '',
    this.values = const [],
    this.valueLabels = const [],
    this.highlight = -1,
    this.stage = 0,
    this.px = 0,
    this.py = 0,
    this.qx = 0,
    this.qy = 0,
  });
}

/// One frame of an animated worked example.
class AnimFrame {
  final String caption;
  final Object visual;

  const AnimFrame({required this.caption, required this.visual});
}

/// A complete animated worked example: a sequence of frames.
/// [kind] is the main visual kind, for reporting coverage.
/// The last frame always shows the answer.
class AnimatedExample {
  final List<AnimFrame> frames;
  final AnimKind kind;
  final String answer;

  const AnimatedExample({
    required this.frames,
    required this.kind,
    required this.answer,
  });
}

/// Labels on the player controls, for the no dash test.
List<String> playerStrings() {
  return const [
    'Watch how it works',
    'Another way to solve it',
    'Play',
    'Pause',
    'Step back',
    'Step forward',
    'Restart',
    'Step',
    'of',
    'Worked example',
  ];
}
