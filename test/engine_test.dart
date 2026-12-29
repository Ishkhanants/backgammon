import 'dart:math';
import 'dart:typed_data';

import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/move_gen.dart';
import 'package:flutter_test/flutter_test.dart';

Int8List board(Map<int, int> mine, Map<int, int> theirs) {
  final b = Int8List(kBoardLen);
  mine.forEach((k, v) => b[k] = v);
  theirs.forEach((k, v) => b[kSide + k] = v);
  b[kOff] = 15 - mine.values.fold(0, (a, c) => a + c);
  b[kSide] = 15 - theirs.values.fold(0, (a, c) => a + c);
  return b;
}

/// Straightforward reference generator: no pooling, hashing or pruning.
Set<String> reference(Variant v, Int8List start, int d1, int d2) {
  final limit = MoveGen.headLimitFor(v, start, d1, d2);
  final byDepth = <int, Map<String, Set<int>>>{};
  bool can(Int8List b, int from, int die, int head) {
    if (b[from] == 0 || (from != 25 && b[25] > 0)) return false;
    final to = from - die;
    if (to <= 0) {
      if ([for (var i = 7; i < 26; i++) b[i]].any((c) => c > 0)) return false;
      return to == 0 || ![for (var i = from + 1; i < 7; i++) b[i]].any((c) => c > 0);
    }
    final m = mirrorPoint(v, to);
    if (v == Variant.classic) return b[kSide + m] < 2;
    if (b[kSide + m] > 0 || (from == 24 && head >= limit)) return false;
    if (b[to] > 0) return true;
    final n = Int8List.fromList(b);
    n[from]--;
    n[to]++;
    for (var lo = 1; lo <= 19; lo++) {
      final wall = [for (var q = lo; q < lo + 6; q++) q];
      if (!wall.contains(m)) continue;
      if (wall.every((q) => n[mirrorPoint(v, q)] > 0)) {
        var first = lo;
        while (first > 1 && n[mirrorPoint(v, first - 1)] > 0) {
          first--;
        }
        if (![for (var q = 0; q < first; q++) n[kSide + q]].any((c) => c > 0)) {
          return false;
        }
      }
    }
    return true;
  }

  void go(Int8List b, List<int> dice, int head, int depth, int firstDie) {
    var any = false;
    for (final die in dice.toSet()) {
      for (var from = 1; from < 26; from++) {
        if (!can(b, from, die, head)) continue;
        any = true;
        final n = Int8List.fromList(b);
        applyStep(v, n, Step(from, die));
        go(n, [...dice]..remove(die), head + (from == 24 ? 1 : 0), depth + 1,
            depth == 0 ? die : firstDie);
      }
    }
    if (!any) {
      byDepth.putIfAbsent(depth, () => {}).putIfAbsent(b.join(','), () => {}).add(firstDie);
    }
  }

  go(start, d1 == d2 ? [d1, d1, d1, d1] : [d1, d2], 0, 0, 0);
  final deepest = byDepth.keys.reduce(max);
  final plays = byDepth[deepest]!;
  if (deepest == 1 && d1 != d2) {
    final hi = max(d1, d2);
    final forced = {for (final e in plays.entries) if (e.value.contains(hi)) e.key};
    if (forced.isNotEmpty) return forced;
  }
  return plays.keys.toSet();
}

void main() {
  for (final v in Variant.values) {
    test('$v: generator matches a naive reference over random games', () {
      final rnd = Random(42), gen = MoveGen(v), solo = MoveGen(v);
      var positions = 0;
      for (var g = 0; g < 12; g++) {
        var b = initialBoard(v);
        while (b[kOff] < 15 && b[kSide] < 15) {
          final d1 = rnd.nextInt(6) + 1, d2 = rnd.nextInt(6) + 1;
          gen.generate(b, d1, d2);
          final got = {for (var i = 0; i < gen.count; i++) gen.boards[i].join(',')};
          expect(got.length, gen.count, reason: 'duplicates');
          expect(got, reference(v, b, d1, d2), reason: '$d1-$d2 ${b.toList()}');

          // Playing one legal step at a time must end on one of those plays.
          final walk = Int8List.fromList(b);
          final dice = d1 == d2 ? [d1, d1, d1, d1] : [d1, d2];
          final limit = MoveGen.headLimitFor(v, b, d1, d2);
          var head = 0;
          while (true) {
            final steps = solo.legalSteps(walk, dice, headUsed: head, headLimit: limit);
            if (steps.isEmpty) break;
            final s = steps[rnd.nextInt(steps.length)];
            applyStep(v, walk, s);
            dice.remove(s.die);
            if (s.from == kHead) head++;
          }
          expect(got, contains(walk.join(',')));

          for (final side in [0, kSide]) {
            expect([for (var i = 0; i < 26; i++) walk[side + i]].reduce((a, c) => a + c), 15);
          }
          b = flipped(gen.boards[rnd.nextInt(gen.count)]);
          positions++;
        }
      }
      expect(positions, greaterThan(500));
    });
  }

  test('classic: must enter from the bar, and dances on a closed board', () {
    final gen = MoveGen(Variant.classic);
    final closed = board({25: 1, 6: 5}, {for (var i = 1; i <= 6; i++) i: 2});
    gen.generate(closed, 3, 4);
    expect(gen.maxDepth, 0);
    expect(gen.count, 1);
  });

  test('classic: larger die is compulsory when only one fits', () {
    final gen = MoveGen(Variant.classic);
    // One checker on 13; after either 6 or 5 the other die is blocked at 2.
    final b = board({13: 1}, {23: 2});
    expect(
      gen.legalSteps(b, [5, 6], headUsed: 0, headLimit: 15),
      [const Step(13, 6)],
    );
  });

  test('nardy: head rule', () {
    final gen = MoveGen(Variant.nardy);
    final start = initialBoard(Variant.nardy);
    gen.generate(start, 6, 6);
    expect(gen.count, 1);
    expect(gen.boards[0][18], 2);
    gen.generate(start, 6, 5);
    expect(gen.boards[0][24], 14);
    gen.generate(start, 5, 5);
    expect([for (var i = 0; i < gen.count; i++) gen.boards[i][24]], everyElement(14));
  });

  test('nardy: a six-point wall needs an enemy checker past it', () {
    final gen = MoveGen(Variant.nardy);
    final mine = {10: 2, 9: 2, 8: 2, 7: 2, 6: 2, 13: 5};
    // Enemy still entirely behind my wall (its head is my point 12).
    final blocked = board(mine, {24: 15});
    expect(
      gen.legalSteps(blocked, [2], headUsed: 0, headLimit: 1),
      isNot(contains(const Step(13, 2))),
    );
    // One enemy checker already ahead of it.
    final open = board(mine, {24: 14, 3: 1});
    expect(
      gen.legalSteps(open, [2], headUsed: 0, headLimit: 1),
      contains(const Step(13, 2)),
    );
  });

  test('win values', () {
    expect(winValue(Variant.classic, board({}, {1: 5})), 1);
    expect(winValue(Variant.classic, board({}, {1: 15})), 2);
    expect(winValue(Variant.classic, board({}, {1: 14, 25: 1})), 3);
    expect(winValue(Variant.nardy, board({}, {24: 15})), 2);
  });
}
