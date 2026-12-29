import 'dart:typed_data';

/// Rule set in play.
enum Variant {
  /// Western backgammon: opposite directions, hitting, doubling cube.
  classic,

  /// Long Nardy: same direction, no hitting, one checker off the head per turn.
  nardy,
}

/// A board is an [Int8List] of [kBoardLen] counts seen by the side to move:
/// `0..25` are its own checkers and `26..51` the opponent's, each in that
/// player's own numbering (24 = start of the route, 1 = last point,
/// [kOff] = borne off, [kBar] = on the bar).
const int kOff = 0;
const int kHead = 24;
const int kBar = 25;
const int kSide = 26;
const int kBoardLen = 52;
const int kCheckers = 15;

/// Translates a point between the two players' numberings (its own inverse).
int mirrorPoint(Variant v, int p) =>
    v == Variant.classic ? 25 - p : (p > 12 ? p - 12 : p + 12);

Int8List initialBoard(Variant v) {
  final b = Int8List(kBoardLen);
  for (final side in const [0, kSide]) {
    if (v == Variant.classic) {
      b[side + 24] = 2;
      b[side + 13] = 5;
      b[side + 8] = 3;
      b[side + 6] = 5;
    } else {
      b[side + kHead] = kCheckers;
    }
  }
  return b;
}

/// The same position seen from the other side of the table.
Int8List flipped(Int8List b) {
  final r = Int8List(kBoardLen);
  flipInto(b, r);
  return r;
}

void flipInto(Int8List b, Int8List r) {
  for (var i = 0; i < kSide; i++) {
    r[i] = b[i + kSide];
    r[i + kSide] = b[i];
  }
}

int pipCount(Int8List b, [int side = 0]) {
  var n = 0;
  for (var i = 1; i <= kBar; i++) {
    n += i * b[side + i];
  }
  return n;
}

/// Points scored when the side to move has borne off all its checkers:
/// 1 single, 2 gammon (mars), 3 backgammon (classic only).
int winValue(Variant v, Int8List b) {
  if (b[kSide + kOff] > 0) return 1;
  if (v == Variant.classic) {
    for (var i = 19; i <= kBar; i++) {
      if (b[kSide + i] > 0) return 3;
    }
  }
  return 2;
}

/// True while the two armies can still get in each other's way.
bool hasContact(Variant v, Int8List b) {
  var myMax = 0, theirMax = 0;
  for (var i = kBar; i > 0; i--) {
    if (myMax == 0 && b[i] > 0) myMax = i;
    if (theirMax == 0 && b[kSide + i] > 0) theirMax = i;
  }
  if (myMax == 0 || theirMax == 0) return false;
  if (v == Variant.classic) return myMax + theirMax > 25;
  for (var i = 1; i <= 24; i++) {
    if (b[kSide + i] > 0 && mirrorPoint(v, i) < myMax) return true;
    if (b[i] > 0 && mirrorPoint(v, i) < theirMax) return true;
  }
  return false;
}
