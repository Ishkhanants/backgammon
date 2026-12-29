import 'dart:math' as math;
import 'dart:typed_data';

import 'board.dart';
import 'cube.dart';
import 'move_gen.dart';
import 'net.dart';

/// Opponent strength. Weaker levels misjudge positions; no level ever sees or
/// influences the dice.
enum AiLevel {
  beginner(rating: 800, noise: 0.40),
  easy(rating: 1100, noise: 0.20),
  medium(rating: 1400, noise: 0.09),
  hard(rating: 1700, noise: 0),
  expert(rating: 2000, noise: 0, lookAhead: true);

  const AiLevel({
    required this.rating,
    required this.noise,
    this.lookAhead = false,
  });

  final int rating;
  final double noise;
  final bool lookAhead;
}

class RankedPlay {
  RankedPlay(this.steps, this.board, this.equity);

  final List<Step> steps;

  /// Position after the play, still from the mover's side.
  final Int8List board;
  double equity;
}

class AiEngine {
  AiEngine(this.variant, this.net)
    : _gen = MoveGen(variant),
      _reply = MoveGen(variant);

  final Variant variant;
  final Net net;
  final MoveGen _gen;
  final MoveGen _reply;
  final Int8List _probe = Int8List(kBoardLen);

  /// Outcome probabilities for the side about to roll.
  List<double> outlook(Int8List board) =>
      List.of(net.evaluate(variant, board), growable: false);

  /// Mover's equity after a play has produced [after].
  double _after(Int8List after) {
    if (after[kOff] == kCheckers) return winValue(variant, after).toDouble();
    flipInto(after, _probe);
    return -equityOf(net.evaluate(variant, _probe));
  }

  /// Every legal play, best first.
  List<RankedPlay> rank(
    Int8List board,
    int d1,
    int d2, {
    bool lookAhead = false,
  }) {
    _gen.generate(board, d1, d2);
    final plays = [
      for (var i = 0; i < _gen.count; i++)
        RankedPlay(
          [
            for (var k = 0; k < _gen.maxDepth; k++)
              Step(_gen.steps[i][k * 2], _gen.steps[i][k * 2 + 1]),
          ],
          Int8List.fromList(_gen.boards[i]),
          _after(_gen.boards[i]),
        ),
    ];
    int byEquity(RankedPlay a, RankedPlay b) => b.equity.compareTo(a.equity);
    plays.sort(byEquity);
    if (!lookAhead || plays.length < 2) return plays;

    final top = plays
        .take(6)
        .where((p) => p.equity > plays.first.equity - 0.16)
        .toList();
    if (top.length < 2) return plays;
    for (final p in top) {
      p.equity = _lookAhead(p.board);
    }
    top.sort(byEquity);
    return [...top, ...plays.skip(top.length)];
  }

  /// Averages over the opponent's 21 rolls, each answered with its best play.
  double _lookAhead(Int8List after) {
    if (after[kOff] == kCheckers) return winValue(variant, after).toDouble();
    return -averageRoll(flipped(after));
  }

  /// Best equity reachable with one particular roll.
  double bestWithRoll(Int8List board, int d1, int d2) {
    _reply.generate(board, d1, d2);
    var best = -9.0;
    for (var i = 0; i < _reply.count; i++) {
      best = math.max(best, _after(_reply.boards[i]));
    }
    return best;
  }

  /// Expected equity before rolling, over all 36 rolls.
  double averageRoll(Int8List board) {
    var sum = 0.0;
    for (var a = 1; a <= 6; a++) {
      for (var b = 1; b <= a; b++) {
        sum += bestWithRoll(board, a, b) * (a == b ? 1 : 2);
      }
    }
    return sum / 36;
  }

  RankedPlay choose(
    Int8List board,
    int d1,
    int d2,
    AiLevel level,
    math.Random random,
  ) {
    final plays = rank(board, d1, d2, lookAhead: level.lookAhead);
    if (level.noise == 0 || plays.length < 2) return plays.first;
    var best = plays.first;
    var bestScore = double.negativeInfinity;
    for (final p in plays) {
      final u = 1 - random.nextDouble();
      final gauss =
          math.sqrt(-2 * math.log(u)) *
          math.cos(2 * math.pi * random.nextDouble());
      final score = p.equity + gauss * level.noise;
      if (score > bestScore) {
        bestScore = score;
        best = p;
      }
    }
    return best;
  }

  CubeAdvice cubeAdvice(Int8List board, CubeContext context) =>
      adviseCube(outlook(board), context);
}
