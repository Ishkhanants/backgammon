import 'dart:typed_data';

import 'board.dart';

/// One checker moved by one die, in the mover's own numbering.
class Step {
  const Step(this.from, this.die);

  final int from;
  final int die;

  int get to => from > die ? from - die : kOff;

  @override
  bool operator ==(Object other) =>
      other is Step && other.from == from && other.die == die;

  @override
  int get hashCode => from * 8 + die;

  @override
  String toString() => '${from == kBar ? 'bar' : from}/${to == 0 ? 'off' : to}';
}

/// Generates every legal play for a roll.
///
/// Results live in pooled buffers ([boards], [steps]) that are valid until the
/// next call, because training and look-ahead call this millions of times.
class MoveGen {
  MoveGen(this.variant);

  final Variant variant;

  /// Resulting positions, still from the mover's side. Only `[0, count)` valid.
  final List<Int8List> boards = [];

  /// Flat `from, die` pairs for each play; [maxDepth] pairs are valid.
  final List<Uint8List> steps = [];
  int count = 0;

  /// How many dice every returned play uses.
  int maxDepth = 0;

  final Int8List _b = Int8List(kBoardLen);
  final Uint8List _path = Uint8List(8);
  final Uint8List _dice = Uint8List(4);
  int _nDice = 0;
  int _headUsed = 0;
  int _headLimit = 1;
  int _hash = 0;
  int _order = 0;

  // Open-addressing set, cleared in O(1) by bumping the stamp.
  static const int _tableSize = 1 << 14;
  final Int64List _keys = Int64List(_tableSize);
  final Int32List _stamps = Int32List(_tableSize);
  int _stamp = 0;

  static final Int64List _zobrist = _makeKeys(kBoardLen * 16);
  static final Int64List _salt = _makeKeys(32, 0x51ed270b);

  static Int64List _makeKeys(int n, [int seed = 0x2545f491]) {
    final r = Int64List(n);
    var s = seed;
    for (var i = 0; i < n; i++) {
      s += 0x9E3779B97F4A7C15;
      var z = s;
      z = (z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9;
      z = (z ^ (z >>> 27)) * 0x94D049BB133111EB;
      r[i] = z ^ (z >>> 31);
    }
    return r;
  }

  /// Checkers that may leave the head this turn. Two are allowed only on the
  /// opening turn with 3-3, 4-4 or 6-6, where one checker alone gets stuck.
  static int headLimitFor(Variant v, Int8List board, int d1, int d2) {
    if (v == Variant.classic) return kCheckers;
    final opening = board[kHead] == kCheckers;
    return opening && d1 == d2 && (d1 == 3 || d1 == 4 || d1 == 6) ? 2 : 1;
  }

  /// All plays for a fresh roll.
  void generate(Int8List board, int d1, int d2) {
    final limit = headLimitFor(variant, board, d1, d2);
    if (d1 == d2) {
      _dice.fillRange(0, 4, d1);
      _begin(board, 0, limit);
      _nDice = 4;
      _dfs(0);
    } else {
      final hi = d1 > d2 ? d1 : d2, lo = d1 > d2 ? d2 : d1;
      _begin(board, 0, limit);
      _nDice = 2;
      _dice[0] = hi;
      _dice[1] = lo;
      _dfs(0);
      _order = 1;
      _dice[0] = lo;
      _dice[1] = hi;
      _dfs(0);
      if (maxDepth == 1) _keepDie(hi);
    }
  }

  /// Single steps the player may take now, given what is left of the turn.
  /// Steps that would waste a playable die are excluded, as the rules demand.
  List<Step> legalSteps(
    Int8List board,
    List<int> dice, {
    required int headUsed,
    required int headLimit,
  }) {
    if (dice.isEmpty) return const [];
    final found = <Step, int>{};
    final after = Int8List(kBoardLen);
    for (final die in dice.toSet()) {
      final rest = [...dice]..remove(die);
      for (var from = kBar; from > 0; from--) {
        _begin(board, headUsed, headLimit);
        if (!_can(from, die)) continue;
        _apply(from, die);
        after.setAll(0, _b);
        final used = headUsed + (from == kHead ? 1 : 0);
        found[Step(from, die)] = 1 + _depthOf(after, rest, used, headLimit);
      }
    }
    if (found.isEmpty) return const [];
    final best = found.values.reduce((a, b) => a > b ? a : b);
    var out = [
      for (final e in found.entries)
        if (e.value == best) e.key,
    ];
    if (best == 1 && dice.length == 2 && dice[0] != dice[1]) {
      final hi = dice[0] > dice[1] ? dice[0] : dice[1];
      if (out.any((s) => s.die == hi)) {
        out = out.where((s) => s.die == hi).toList();
      }
    }
    return out;
  }

  int _depthOf(Int8List board, List<int> dice, int headUsed, int headLimit) {
    if (dice.isEmpty) return 0;
    _begin(board, headUsed, headLimit);
    _nDice = dice.length;
    _dice.setAll(0, dice);
    _dfs(0);
    if (dice.length == 2 && dice[0] != dice[1] && maxDepth < 2) {
      _order = 1;
      _dice[0] = dice[1];
      _dice[1] = dice[0];
      _dfs(0);
    }
    return maxDepth;
  }

  void _begin(Int8List board, int headUsed, int headLimit) {
    _b.setAll(0, board);
    _headUsed = headUsed;
    _headLimit = headLimit;
    _hash = 0;
    _order = 0;
    _stamp++;
    count = 0;
    maxDepth = 0;
  }

  bool _firstVisit(int key) {
    var i = key & (_tableSize - 1);
    while (_stamps[i] == _stamp) {
      if (_keys[i] == key) return false;
      i = (i + 1) & (_tableSize - 1);
    }
    _stamps[i] = _stamp;
    _keys[i] = key;
    return true;
  }

  void _dfs(int depth) {
    if (depth == _nDice) {
      _leaf(depth);
      return;
    }
    final die = _dice[depth];
    var any = false;
    final onBar = _b[kBar] > 0;
    final top = onBar ? kBar : 24;
    final bottom = onBar ? kBar : 1;
    for (var from = top; from >= bottom; from--) {
      if (_b[from] <= 0 || !_can(from, die)) continue;
      any = true;
      final hashBefore = _hash;
      final hit = _apply(from, die);
      _path[depth * 2] = from;
      _path[depth * 2 + 1] = die;
      if (_firstVisit(_hash ^ _salt[depth * 2 + _order])) _dfs(depth + 1);
      _undo(from, die, hit);
      _hash = hashBefore;
    }
    if (!any) _leaf(depth);
  }

  void _leaf(int depth) {
    if (depth < maxDepth) return;
    if (depth > maxDepth) {
      maxDepth = depth;
      count = 0;
    }
    if (!_firstVisit(_hash ^ _salt[16 + depth])) return;
    if (count == boards.length) {
      boards.add(Int8List(kBoardLen));
      steps.add(Uint8List(8));
    }
    boards[count].setAll(0, _b);
    steps[count].setAll(0, _path);
    count++;
  }

  /// When only one die can be played it must be the larger one if possible.
  void _keepDie(int die) {
    var kept = 0;
    for (var i = 0; i < count; i++) {
      if (steps[i][1] != die) continue;
      if (i != kept) {
        boards[kept].setAll(0, boards[i]);
        steps[kept].setAll(0, steps[i]);
      }
      kept++;
    }
    if (kept > 0) count = kept;
  }

  bool _can(int from, int die) {
    final b = _b;
    if (b[from] <= 0) return false;
    if (from != kBar && b[kBar] > 0) return false;
    final to = from - die;
    if (to > 0) {
      if (variant == Variant.classic) return b[kSide + 25 - to] < 2;
      final m = to > 12 ? to - 12 : to + 12;
      if (b[kSide + m] > 0) return false;
      if (from == kHead && _headUsed >= _headLimit) return false;
      return b[to] > 0 || _primeAllowed(from, m);
    }
    for (var i = 7; i <= kBar; i++) {
      if (b[i] > 0) return false;
    }
    if (to == 0) return true;
    for (var i = from + 1; i <= 6; i++) {
      if (b[i] > 0) return false;
    }
    return true;
  }

  /// Long Nardy: six points in a row may only be held once at least one enemy
  /// checker is already past them. [m] is the new point in enemy numbering.
  bool _primeAllowed(int from, int m) {
    final vacated = _b[from] == 1 ? mirrorPoint(variant, from) : -1;
    var lo = m, hi = m;
    while (lo > 1 && lo - 1 != vacated && _b[_mine(lo - 1)] > 0) {
      lo--;
    }
    while (hi < 24 && hi + 1 != vacated && _b[_mine(hi + 1)] > 0) {
      hi++;
    }
    if (hi - lo < 5) return true;
    for (var i = 0; i < lo; i++) {
      if (_b[kSide + i] > 0) return true;
    }
    return false;
  }

  static int _mine(int m) => m > 12 ? m - 12 : m + 12;

  void _bump(int slot, int delta) {
    final n = _b[slot];
    _hash ^= _zobrist[slot * 16 + n] ^ _zobrist[slot * 16 + n + delta];
    _b[slot] = n + delta;
  }

  bool _apply(int from, int die) {
    final to = from > die ? from - die : 0;
    if (from == kHead) _headUsed++;
    _bump(from, -1);
    _bump(to, 1);
    if (to > 0 && variant == Variant.classic && _b[kSide + 25 - to] == 1) {
      _bump(kSide + 25 - to, -1);
      _bump(kSide + kBar, 1);
      return true;
    }
    return false;
  }

  void _undo(int from, int die, bool hit) {
    final to = from > die ? from - die : 0;
    if (from == kHead) _headUsed--;
    _b[from]++;
    _b[to]--;
    if (hit) {
      _b[kSide + 25 - to]++;
      _b[kSide + kBar]--;
    }
  }
}

/// Plays [step] on [board] in place and reports whether it hit a blot.
bool applyStep(Variant v, Int8List board, Step step) {
  final to = step.to;
  board[step.from]--;
  board[to]++;
  if (v == Variant.classic && to > 0) {
    final slot = kSide + 25 - to;
    if (board[slot] == 1) {
      board[slot] = 0;
      board[kSide + kBar]++;
      return true;
    }
  }
  return false;
}
