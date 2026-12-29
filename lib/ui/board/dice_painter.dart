import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

typedef _V = (double, double, double);

_V _cross(_V a, _V b) => (
  a.$2 * b.$3 - a.$3 * b.$2,
  a.$3 * b.$1 - a.$1 * b.$3,
  a.$1 * b.$2 - a.$2 * b.$1,
);

/// Unit axes (across, down the page is +y) and outward normal of each face.
const Map<int, (_V, _V)> _faces = {
  1: ((1, 0, 0), (0, 1, 0)),
  6: ((-1, 0, 0), (0, 1, 0)),
  2: ((1, 0, 0), (0, 0, -1)),
  5: ((1, 0, 0), (0, 0, 1)),
  3: ((0, 0, -1), (0, 1, 0)),
  4: ((0, 0, 1), (0, 1, 0)),
};

const Map<int, List<Offset>> _pips = {
  1: [Offset.zero],
  2: [Offset(-1, -1), Offset(1, 1)],
  3: [Offset(-1, -1), Offset.zero, Offset(1, 1)],
  4: [Offset(-1, -1), Offset(1, -1), Offset(-1, 1), Offset(1, 1)],
  5: [Offset(-1, -1), Offset(1, -1), Offset.zero, Offset(-1, 1), Offset(1, 1)],
  6: [
    Offset(-1, -1), Offset(1, -1), Offset(-1, 0),
    Offset(1, 0), Offset(-1, 1), Offset(1, 1),
  ],
};

/// A 3x3 rotation, row major.
class _Rot {
  const _Rot(this.m);

  /// Turns the cube so that [face] looks at the viewer.
  factory _Rot.facing(int face) {
    final (u, v) = _faces[face]!;
    final n = _cross(u, v);
    return _Rot([u.$1, u.$2, u.$3, v.$1, v.$2, v.$3, n.$1, n.$2, n.$3]);
  }

  factory _Rot.about(double ax, double ay, double az, double angle) {
    final len = math.sqrt(ax * ax + ay * ay + az * az);
    final x = ax / len, y = ay / len, z = az / len;
    final c = math.cos(angle), s = math.sin(angle), t = 1 - c;
    return _Rot([
      t * x * x + c, t * x * y - s * z, t * x * z + s * y,
      t * x * y + s * z, t * y * y + c, t * y * z - s * x,
      t * x * z - s * y, t * y * z + s * x, t * z * z + c,
    ]);
  }

  final List<double> m;

  _V apply(_V v) => (
    m[0] * v.$1 + m[1] * v.$2 + m[2] * v.$3,
    m[3] * v.$1 + m[4] * v.$2 + m[5] * v.$3,
    m[6] * v.$1 + m[7] * v.$2 + m[8] * v.$3,
  );

  _Rot after(_Rot o) => _Rot([
    for (var r = 0; r < 3; r++)
      for (var c = 0; c < 3; c++)
        m[r * 3] * o.m[c] + m[r * 3 + 1] * o.m[c + 3] + m[r * 3 + 2] * o.m[c + 6],
  ]);
}

/// Draws a die at [center]. [t] runs 0..1 while it tumbles in from [from].
void paintDie(
  Canvas canvas, {
  required Offset center,
  required double size,
  required int face,
  required double t,
  required Offset from,
  required int seed,
  bool used = false,
}) {
  final rnd = math.Random(seed * 31 + face);
  final rest = (rnd.nextDouble() - 0.5) * 0.34;
  final slow = 1 - math.pow(1 - t, 3).toDouble();
  final travel = from - center;
  final hop = (math.sin(slow * math.pi * 2.5) * (1 - slow)).abs();
  final at = center + travel * (1 - slow) - Offset(0, hop * size * 0.7);
  final spin = (1 - slow) * (7 + rnd.nextDouble() * 4);
  // Roll about the axis at right angles to the direction of travel.
  var rot = _Rot.about(0, 0, 1, rest + (1 - slow) * (rnd.nextDouble() - 0.5) * 3)
      .after(_Rot.about(travel.dy + 0.01, -travel.dx, 0.25, spin))
      .after(_Rot.facing(face));
  if (t >= 1) rot = _Rot.about(0, 0, 1, rest).after(_Rot.facing(face));

  final half = size / 2;
  final alpha = used ? 0.38 : 1.0;
  if (!used) {
    canvas.drawCircle(
      center + travel * (1 - slow) + Offset(size * 0.05, size * (0.12 + hop * 0.25)),
      size * 0.58,
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: 0.38 - hop * 0.15)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * (0.09 + hop * 0.12)),
    );
  }

  for (final MapEntry(key: value, value: (u0, v0)) in _faces.entries) {
    final u = rot.apply(u0), v = rot.apply(v0), n = rot.apply(_cross(u0, v0));
    if (n.$3 <= 0.02) continue;
    canvas.save();
    canvas.transform(
      Float64List.fromList([
        u.$1 * half, u.$2 * half, 0, 0,
        v.$1 * half, v.$2 * half, 0, 0,
        0, 0, 1, 0,
        at.dx + n.$1 * half, at.dy + n.$2 * half, 0, 1,
      ]),
    );
    final lit = (0.62 + 0.38 * n.$3 - 0.10 * n.$1 - 0.14 * n.$2).clamp(0.0, 1.0);
    Color shade(Color c) =>
        Color.lerp(const Color(0xFF3B2618), c, lit)!.withValues(alpha: alpha);
    const cell = Rect.fromLTRB(-1, -1, 1, 1);
    final turning = n.$3 < 0.98;
    canvas.drawRRect(
      RRect.fromRectAndRadius(cell, Radius.circular(turning ? 0.12 : 0.3)),
      Paint()..color = shade(const Color(0xFFD9C6A4)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cell.deflate(0.07), const Radius.circular(0.27)),
      Paint()..color = shade(const Color(0xFFFCF4E5)),
    );
    final pip = Paint()..color = shade(const Color(0xFF7A1F1A));
    for (final o in _pips[value]!) {
      canvas.drawCircle(o * 0.5, value == 1 ? 0.24 : 0.17, pip);
    }
    canvas.restore();
  }
}
