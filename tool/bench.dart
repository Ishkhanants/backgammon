// Measures each level against Hard and prints opening choices.
//
//   dart compile exe tool/bench.dart -o bench.exe
//   bench.exe <classic|nardy> <seconds> <workers> [all|level,level] [weights.bin]
//
// Games come in pairs on the same dice with the sides swapped, so most of the
// luck cancels and a minute is enough to rank clearly different levels.
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:backgammon/engine/ai.dart';
import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/net.dart';

Future<void> main(List<String> args) async {
  final v = Variant.values.byName(args[0]);
  final seconds = int.parse(args[1]), workers = int.parse(args[2]);
  final bytes = File(args.length > 4 ? args[4] : 'assets/ai/${v.name}.bin').readAsBytesSync();
  final ai = AiEngine(v, Net.fromBytes(bytes));
  for (final (a, b) in const [(3, 1), (4, 2), (6, 1), (5, 3), (6, 5), (6, 6)]) {
    final watch = Stopwatch()..start();
    final best = ai.rank(initialBoard(v), a, b, lookAhead: true).first;
    stdout.writeln('$a$b: ${best.steps.join(' ')}  ${best.equity.toStringAsFixed(3)}  ${watch.elapsedMilliseconds} ms');
  }
  final only = args.length > 3 && args[3] != 'all' ? args[3].split(',') : null;
  final levels = [
    for (final l in AiLevel.values)
      if (l != AiLevel.hard && (only == null || only.contains(l.name))) l,
  ];
  final runs = <Future<List<double>>>[
    for (var w = 0; w < workers; w++)
      Isolate.run(() => play(v, bytes, levels[w % levels.length], seconds, w)),
  ];
  final results = await Future.wait(runs);
  for (final l in levels) {
    var n = 0.0, sum = 0.0, squares = 0.0, wins = 0.0;
    for (var w = 0; w < workers; w++) {
      if (levels[w % levels.length] != l) continue;
      n += results[w][0];
      sum += results[w][1];
      squares += results[w][2];
      wins += results[w][3];
    }
    final mean = sum / n, error = sqrt((squares / n - mean * mean) / n);
    stdout.writeln(
      '${v.name} ${l.name} vs hard: ${mean.toStringAsFixed(3)} +- ${error.toStringAsFixed(3)} '
      'points/game, wins ${(100 * wins / n).toStringAsFixed(1)}%, ${n.round() * 2} games',
    );
  }
}

/// Returns the number of pairs, the sum and the sum of squares of [level]'s
/// points per game in each pair, and its wins in units of pairs.
List<double> play(Variant v, Uint8List bytes, AiLevel level, int seconds, int seed) {
  final ai = AiEngine(v, Net.fromBytes(bytes));
  final noise = Random(seed + 100);
  final watch = Stopwatch()..start();
  var n = 0, sum = 0.0, squares = 0.0, wins = 0.0;
  while (watch.elapsedMilliseconds < seconds * 1000) {
    var points = 0.0;
    for (final starter in const [0, 1]) {
      final dice = Random(seed * 1000003 + n);
      final won = game(ai, v, level, starter, dice, noise);
      points += won / 2;
      if (won > 0) wins += 0.5;
    }
    n++;
    sum += points;
    squares += points * points;
  }
  return [n.toDouble(), sum, squares, wins];
}

/// Points won by [level], as player 0, against Hard.
double game(AiEngine ai, Variant v, AiLevel level, int turn, Random dice, Random noise) {
  var board = initialBoard(v);
  while (true) {
    final a = dice.nextInt(6) + 1, b = dice.nextInt(6) + 1;
    final p = ai.choose(board, a, b, turn == 0 ? level : AiLevel.hard, noise);
    if (p.board[kOff] == kCheckers) return winValue(v, p.board) * (turn == 0 ? 1.0 : -1.0);
    board = flipped(p.board);
    turn = 1 - turn;
  }
}
