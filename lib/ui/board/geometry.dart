import 'dart:math' as math;
import 'dart:ui';

import '../../engine/board.dart';

/// Where things sit on a board of a given size. Player 0 is at the bottom with
/// point 1 in the lower right corner.
class BoardGeometry {
  BoardGeometry(this.variant, this.size) {
    rim = size.shortestSide * 0.024;
    column = (size.width - rim * 3) / (12 + _barColumns + _trayColumns);
    inner = Rect.fromLTRB(rim, rim, size.width - rim, size.height - rim);
    final half = column * 6;
    left = Rect.fromLTWH(rim, rim, half, inner.height);
    right = Rect.fromLTWH(rim + half + column * _barColumns, rim, half, inner.height);
    tray = Rect.fromLTRB(right.right + rim, rim, size.width - rim, size.height - rim);
    checker = math.min(column * 0.97, inner.height * 0.43 / 5);
    pointLength = inner.height * 0.41;
    cube = math.min(tray.width * 0.86, inner.height * 0.12);
    slab = math.min((tray.height - cube * 1.5) / 2 / kCheckers, checker * 0.3);
  }

  static const _barColumns = 0.96;
  static const _trayColumns = 1.05;

  final Variant variant;
  final Size size;
  late final double rim, column, checker, pointLength, cube, slab;
  late final Rect inner, left, right, tray;

  /// Centre x of a point in player 0's numbering.
  double pointX(int p) {
    final c = p > 12 ? p - 13 : 12 - p;
    final half = c < 6 ? left : right;
    return half.left + (c % 6 + 0.5) * column;
  }

  bool isTop(int p) => p > 12;

  /// Centre of the [index]th of [count] checkers in a player's [slot].
  Offset spot(int player, int slot, int index, int count) {
    if (slot == kOff) {
      final y = (index + 0.5) * slab;
      return Offset(
        tray.center.dx,
        player == 0 ? tray.bottom - y : tray.top + y,
      );
    }
    if (slot == kBar) {
      final step = checker * (count > 4 ? 3 / (count - 1) : 1);
      final away = checker * 0.9 + index * step;
      return Offset(
        (left.right + right.left) / 2,
        inner.center.dy + (player == 0 ? -away : away),
      );
    }
    final p = player == 0 ? slot : mirrorPoint(variant, slot);
    final room = math.max(pointLength, checker * 5);
    final step = count < 2
        ? checker
        : math.min(checker, (room - checker) / (count - 1));
    final along = checker / 2 + index * step;
    return Offset(pointX(p), isTop(p) ? inner.top + along : inner.bottom - along);
  }

  /// The slot under [o] in player 0's numbering, or null on the frame.
  int? hit(Offset o) {
    if (o.dx > right.right) return kOff;
    if (o.dx > left.right && o.dx < right.left) return kBar;
    final inLeft = o.dx <= left.right;
    final half = inLeft ? left : right;
    final c = ((o.dx - half.left) / column).floor().clamp(0, 5) + (inLeft ? 0 : 6);
    return o.dy < inner.center.dy ? 13 + c : 12 - c;
  }

  Offset cubeCenter(int owner) {
    final reach = tray.height / 2 - slab * kCheckers - cube * 0.55;
    return Offset(
      tray.center.dx,
      tray.center.dy + (owner < 0 ? 0 : (owner == 0 ? 1 : -1) * math.max(0, math.min(reach, cube * 0.5))),
    );
  }

  Offset diceCenter(int player) => (player == 0 ? right : left).center;

  double get die => math.min(checker * 1.22, column * 1.3);

  /// Centre of die [i] of [n] in the row at [player]'s side.
  Offset dieSpot(int player, int i, int n) =>
      diceCenter(player) + Offset((i - (n - 1) / 2) * die * 1.16, 0);

  bool hitsDice(Offset o, int player, int n) => Rect.fromCenter(
    center: diceCenter(player),
    width: die * 1.16 * n + die * 0.5,
    height: die * 1.8,
  ).contains(o);
}
