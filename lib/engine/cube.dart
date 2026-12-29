import 'dart:math' as math;

import 'net.dart';

/// Score and cube as seen by the player about to roll.
class CubeContext {
  const CubeContext({
    required this.away,
    required this.opponentAway,
    required this.cube,
    required this.ownsCube,
    required this.crawford,
  });

  /// Points still needed to win the match.
  final int away;
  final int opponentAway;
  final int cube;
  final bool ownsCube;
  final bool crawford;
}

class CubeAdvice {
  const CubeAdvice({required this.shouldDouble, required this.shouldTake});

  final bool shouldDouble;

  /// Whether the other player should accept if doubled now.
  final bool shouldTake;
}

const double _gammonRate = 0.22;

/// Chance of winning from [n] away against a player who is 1 away, once the
/// Crawford game is over (the trailer doubles at once every game).
double _postCrawford(int n) {
  if (n <= 0) return 1;
  if (n == 1) return 0.5;
  return 0.5 *
      ((1 - _gammonRate) * _postCrawford(n - 2) +
          _gammonRate * _postCrawford(n - 4));
}

/// Chance of winning a match when [a] away against [b] away.
double matchEquity(int a, int b, {bool postCrawford = false}) {
  if (a <= 0) return 1;
  if (b <= 0) return 0;
  if (a == b) return 0.5;
  if (a > b) return 1 - matchEquity(b, a, postCrawford: postCrawford);
  if (a == 1) {
    if (postCrawford) return 1 - _postCrawford(b);
    return 1 -
        0.5 *
            ((1 - _gammonRate) * _postCrawford(b - 1) +
                _gammonRate * _postCrawford(b - 2));
  }
  return 0.5 + 0.85 * (b - a) / (b + 6); // Janowski's approximation
}

CubeAdvice adviseCube(List<double> p, CubeContext c) {
  final post = !c.crawford && (c.away == 1 || c.opponentAway == 1);
  double after(int mine, int theirs) => matchEquity(
    c.away - mine,
    c.opponentAway - theirs,
    postCrawford: post || c.crawford,
  );

  /// Match-winning chance if the game is played out at [stake], with the win
  /// probability shifted by [edge] for the value of owning the cube.
  double playOut(int stake, double edge) {
    final win = (p[oWin] + edge).clamp(0.0, 1.0);
    final lose = 1 - win;
    final wg = math.min(p[oWinG], win), wb = math.min(p[oWinBg], wg);
    final lg = math.min(p[oLoseG], lose), lb = math.min(p[oLoseBg], lg);
    return (win - wg) * after(stake, 0) +
        (wg - wb) * after(2 * stake, 0) +
        wb * after(3 * stake, 0) +
        (lose - lg) * after(0, stake) +
        (lg - lb) * after(0, 2 * stake) +
        lb * after(0, 3 * stake);
  }

  // A cube the taker can still use is worth about 3% extra wins to them.
  final live = c.opponentAway > 2 * c.cube;
  final cash = after(c.cube, 0);
  final taken = playOut(2 * c.cube, live ? -0.03 : 0);
  final take = taken < cash;
  if (c.crawford || c.away <= c.cube) {
    return CubeAdvice(shouldDouble: false, shouldTake: take);
  }
  if (c.opponentAway == 1) {
    return CubeAdvice(shouldDouble: true, shouldTake: take);
  }
  final hold = playOut(c.cube, c.ownsCube ? 0.03 : 0);
  final gain = math.min(taken, cash) - hold;
  final needed = (c.ownsCube ? 0.47 : 0.38) * (cash - hold);
  return CubeAdvice(
    shouldDouble: cash > hold && gain > needed,
    shouldTake: take,
  );
}
