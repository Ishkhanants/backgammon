import 'dart:math' as math;
import 'dart:typed_data';

import 'board.dart';

/// Indices into the network's output vector. All are probabilities for the
/// side about to roll; gammon chances include backgammons.
const int oWin = 0, oWinG = 1, oWinBg = 2, oLoseG = 3, oLoseBg = 4;

/// Small position evaluator: sparse inputs, one hidden layer, five outputs.
///
/// Trained by self-play in `tool/train.dart`; this class also holds the weight
/// update so training and play cannot drift apart.
class Net {
  Net._(this._raw)
    : _w1 = Float32x4List.sublistView(_raw, 0, (inputs + 1) * _h4),
      _w2 = Float32x4List.sublistView(_raw, (inputs + 1) * _h4, _blocks - 2),
      _bias = Float32List.sublistView(_raw, _blocks - 2);

  /// Wraps existing memory, which must be 16-byte aligned and [floats] long.
  factory Net.over(Float32x4List memory) => Net._(memory);

  factory Net.fromBytes(Uint8List bytes) {
    final raw = Float32x4List(_blocks);
    final view = Uint8List.sublistView(raw);
    if (bytes.length != view.length) {
      throw FormatException('Bad network size: ${bytes.length}');
    }
    view.setAll(0, bytes);
    return Net._(raw);
  }

  static const int inputs = 200;
  static const int hidden = 128;
  static const int outputs = 5;
  static const int _h4 = hidden ~/ 4;
  static const int _blocks = (inputs + 1) * _h4 + outputs * _h4 + 2;
  static const int floats = _blocks * 4;

  final Float32x4List _raw;
  final Float32x4List _w1;
  final Float32x4List _w2;
  final Float32List _bias;

  final Float32x4List _sum = Float32x4List(_h4);
  final Float32x4List _act = Float32x4List(_h4);
  final Float32List out = Float32List(outputs);

  final Int32List _idx = Int32List(80);
  final Float32List _val = Float32List(80);
  int _n = 0;

  Uint8List toBytes() => Uint8List.fromList(Uint8List.sublistView(_raw));

  void randomize(math.Random r) {
    final f = Float32List.sublistView(_raw);
    for (var i = 0; i < f.length; i++) {
      f[i] = (r.nextDouble() - 0.5) * 0.2;
    }
    _bias.fillRange(0, _bias.length, 0);
    _bias[oWinG] = _bias[oLoseG] = -1.5;
    _bias[oWinBg] = _bias[oLoseBg] = -4;
  }

  void _put(int i, double v) {
    _idx[_n] = i;
    _val[_n++] = v;
  }

  void _encode(Variant v, Int8List b) {
    _n = 0;
    final pips = [0, 0];
    for (var s = 0; s < 2; s++) {
      final side = s * kSide, base = s * 100;
      for (var p = 1; p <= 24; p++) {
        final c = b[side + p];
        if (c == 0) continue;
        pips[s] += c * p;
        final o = base + (p - 1) * 4;
        if (c == 1) {
          _put(o, 1);
        } else if (c == 2) {
          _put(o + 1, 1);
        } else {
          _put(o + 2, 1);
          if (c > 3) _put(o + 3, (c - 3) * 0.5);
        }
      }
      final bar = b[side + kBar];
      pips[s] += bar * kBar;
      if (bar > 0) _put(base + 96, bar * 0.5);
      if (b[side] > 0) _put(base + 97, b[side] / 15);
      _put(base + 98, pips[s] / 167);
    }
    if (hasContact(v, b)) _put(99, 1);
    _put(199, ((pips[1] - pips[0]) / 50).clamp(-2.0, 2.0));
    _put(inputs, 1); // hidden bias
  }

  /// Evaluates [b] for the side about to roll. The result is in [out].
  Float32List evaluate(Variant v, Int8List b) {
    _encode(v, b);
    final sum = _sum, act = _act, w1 = _w1, w2 = _w2;
    sum.fillRange(0, _h4, Float32x4.zero());
    for (var k = 0; k < _n; k++) {
      final o = _idx[k] * _h4;
      final x = Float32x4.splat(_val[k]);
      for (var j = 0; j < _h4; j++) {
        sum[j] += w1[o + j] * x;
      }
    }
    final one = Float32x4.splat(1);
    for (var j = 0; j < _h4; j++) {
      act[j] = sum[j] / (one + sum[j].abs());
    }
    for (var o = 0; o < outputs; o++) {
      var acc = Float32x4.zero();
      final base = o * _h4;
      for (var j = 0; j < _h4; j++) {
        acc += w2[base + j] * act[j];
      }
      final z = acc.x + acc.y + acc.z + acc.w + _bias[o];
      out[o] = 1 / (1 + math.exp(-z));
    }
    return out;
  }

  /// One gradient step moving the last evaluated position toward [target].
  void learn(Float32List target, double rate) {
    final sum = _sum, act = _act, w1 = _w1, w2 = _w2;
    final one = Float32x4.splat(1);
    final e0 = List.generate(
      outputs,
      (o) => Float32x4.splat((target[o] - out[o]) * rate),
      growable: false,
    );
    for (var j = 0; j < _h4; j++) {
      final d = one / (one + sum[j].abs());
      var back = Float32x4.zero();
      for (var o = 0; o < outputs; o++) {
        final i = o * _h4 + j;
        back += w2[i] * e0[o];
        w2[i] += act[j] * e0[o];
      }
      sum[j] = back * d * d;
    }
    for (var o = 0; o < outputs; o++) {
      _bias[o] += e0[o].x;
    }
    for (var k = 0; k < _n; k++) {
      final o = _idx[k] * _h4;
      final x = Float32x4.splat(_val[k]);
      for (var j = 0; j < _h4; j++) {
        w1[o + j] += sum[j] * x;
      }
    }
  }
}

/// Expected points per game, ignoring the cube, for the side [p] describes.
double equityOf(List<double> p) =>
    2 * p[oWin] - 1 + p[oWinG] + p[oWinBg] - p[oLoseG] - p[oLoseBg];

/// Rewrites [p] for the other player into [r].
void flipOutputs(Float32List p, Float32List r) {
  final win = p[oWin], wg = p[oWinG], wb = p[oWinBg];
  final lg = p[oLoseG], lb = p[oLoseBg];
  r[oWin] = 1 - win;
  r[oWinG] = lg;
  r[oWinBg] = lb;
  r[oLoseG] = wg;
  r[oLoseBg] = wb;
}

/// Exact outputs, for the winner, of a finished game worth [points].
void wonOutputs(int points, Float32List r) {
  r[oWin] = 1;
  r[oWinG] = points > 1 ? 1 : 0;
  r[oWinBg] = points > 2 ? 1 : 0;
  r[oLoseG] = 0;
  r[oLoseBg] = 0;
}
