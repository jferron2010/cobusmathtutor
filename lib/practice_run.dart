// Ten question practice runs.
//
// Every practice run is exactly 10 questions drawn from a
// pool: the pool is shuffled, items are taken in order, and
// when the pool holds fewer than 10 the shuffled pool cycles
// again with a fresh shuffle. The same exercise never appears
// twice in a row when the pool has at least two exercises, so
// repeats in small pools still feel varied.

import 'dart:math';

/// Questions in one practice run.
const int runLength = 10;

/// Build one run of [length] items from [pool].
///
/// The pool is shuffled and taken in order. When the pool is
/// smaller than the run, reshuffled copies cycle until the
/// run is full, and the first item of each new cycle is
/// swapped away when it would repeat the previous item.
/// An empty pool gives an empty run.
List<T> buildRun<T>(List<T> pool, {int length = runLength, Random? random}) {
  if (pool.isEmpty || length <= 0) return <T>[];
  final rng = random ?? Random();
  final run = <T>[];
  while (run.length < length) {
    final cycle = List<T>.of(pool)..shuffle(rng);
    if (run.isNotEmpty && cycle.length > 1 && cycle.first == run.last) {
      final swapAt = cycle.indexWhere((item) => item != run.last);
      if (swapAt > 0) {
        final first = cycle[0];
        cycle[0] = cycle[swapAt];
        cycle[swapAt] = first;
      }
    }
    for (final item in cycle) {
      if (run.length >= length) break;
      run.add(item);
    }
  }
  return run;
}

/// A cycling deck for boss battle questions: draws every pool
/// item once per shuffle, then reshuffles, never repeating
/// the same item twice in a row across the reshuffle when
/// the pool has at least two items.
class CyclingDeck<T> {
  final List<T> _pool;
  final Random _rng;
  List<T> _deck = <T>[];
  int _index = 0;
  T? _lastDrawn;

  CyclingDeck(List<T> pool, {Random? random})
    : _pool = List<T>.of(pool),
      _rng = random ?? Random() {
    _reshuffle();
  }

  void _reshuffle() {
    _deck = List<T>.of(_pool)..shuffle(_rng);
    if (_lastDrawn != null && _deck.length > 1 && _deck.first == _lastDrawn) {
      final swapAt = _deck.indexWhere((item) => item != _lastDrawn);
      if (swapAt > 0) {
        final first = _deck[0];
        _deck[0] = _deck[swapAt];
        _deck[swapAt] = first;
      }
    }
    _index = 0;
  }

  bool get isEmpty => _pool.isEmpty;

  /// The item at the top of the deck, without drawing it.
  T get current {
    if (_deck.isEmpty) throw StateError('deck is empty');
    return _deck[_index];
  }

  /// Move to the next item, reshuffling at the end of a cycle.
  void advance() {
    if (_deck.isEmpty) return;
    _lastDrawn = _deck[_index];
    _index++;
    if (_index >= _deck.length) _reshuffle();
  }
}
