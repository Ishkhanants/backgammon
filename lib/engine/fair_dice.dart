import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Dice that are fixed before the first move and can be checked afterwards.
///
/// A random [seed] is drawn at the start of a game and its [commitment]
/// (SHA-256 of the seed) is shown straight away. Roll `n` is read from
/// SHA-256 of `"seed:n"`, so nothing that happens on the board can change it.
/// Once the game ends the seed is revealed and anyone can recompute the rolls.
class FairDice {
  FairDice(this.seed);

  factory FairDice.random([Random? random]) {
    final r = random ?? Random.secure();
    return FairDice(
      List.generate(
        16,
        (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
    );
  }

  /// The same dice for every player in the world on a given day.
  factory FairDice.daily(DateTime day) {
    final date =
        '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
        '${'${day.day}'.padLeft(2, '0')}';
    return FairDice(
      sha256.convert(utf8.encode('daily:$date')).toString().substring(0, 32),
    );
  }

  final String seed;

  String get commitment => sha256.convert(utf8.encode(seed)).toString();

  /// Roll number [n], counting from 1.
  (int, int) roll(int n) {
    final found = <int>[];
    for (var block = 0; ; block++) {
      final text = block == 0 ? '$seed:$n' : '$seed:$n:$block';
      for (final byte in sha256.convert(utf8.encode(text)).bytes) {
        // 252 = 42 * 6; dropping the rest keeps all six faces equally likely.
        if (byte >= 252) continue;
        found.add(byte % 6 + 1);
        if (found.length == 2) return (found[0], found[1]);
      }
    }
  }
}
