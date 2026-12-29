import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../engine/board.dart';
import '../look.dart';
import 'board_theme.dart';
import 'dice_painter.dart';
import 'geometry.dart';

/// Frame, field and points. Static, so it lives in its own layer.
class BoardBasePainter extends CustomPainter {
  BoardBasePainter(this.theme, this.art);

  final BoardTheme theme;
  final BoardArt art;

  static Paint _tiled(ui.Image image, double scale) => Paint()
    ..shader = ImageShader(
      image,
      TileMode.mirror,
      TileMode.mirror,
      Matrix4.diagonal3Values(scale, scale, 1).storage,
      filterQuality: FilterQuality.medium,
    );

  @override
  void paint(Canvas canvas, Size size) {
    final g = BoardGeometry(Variant.classic, size);
    final scale = size.longestSide / 1100;
    final radius = Radius.circular(g.rim * 0.9);
    final outer = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(outer, _tiled(art.frame, scale));
    canvas.drawRRect(
      outer.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0x33FFFFFF),
    );

    final field = _tiled(art.field, scale);
    for (final half in [g.left, g.right]) {
      canvas.drawRect(half, field);
      canvas.save();
      canvas.clipRect(half);
      _points(canvas, g, half);
      _innerShadow(canvas, half, g.rim);
      canvas.restore();
    }

    final mid = g.inner.center.dy;
    final gap = g.cube * 0.75;
    for (final r in [
      Rect.fromLTRB(g.tray.left, g.tray.top, g.tray.right, mid - gap),
      Rect.fromLTRB(g.tray.left, mid + gap, g.tray.right, g.tray.bottom),
    ]) {
      final well = RRect.fromRectAndRadius(r, Radius.circular(g.rim * 0.5));
      canvas.save();
      canvas.clipRRect(well);
      canvas.drawRect(r, Paint()..color = const Color(0x8C000000));
      _innerShadow(canvas, r, g.rim);
      canvas.restore();
    }

    // The fold between the two halves.
    final x = (g.left.right + g.right.left) / 2;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = const Color(0x59000000)
        ..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(x + 1.5, 0),
      Offset(x + 1.5, size.height),
      Paint()..color = const Color(0x26FFFFFF),
    );
  }

  void _points(Canvas canvas, BoardGeometry g, Rect half) {
    for (var i = 0; i < 6; i++) {
      for (final top in const [true, false]) {
        final x = half.left + i * g.column;
        final base = top ? half.top : half.bottom;
        final tip = top ? base + g.pointLength : base - g.pointLength;
        final path = Path()
          ..moveTo(x + g.column * 0.05, base)
          ..lineTo(x + g.column * 0.95, base)
          ..lineTo(x + g.column / 2, tip)
          ..close();
        final color = i.isEven == top ? theme.pointA : theme.pointB;
        canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.88));
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = const Color(0x2E000000),
        );
      }
    }
  }

  void _innerShadow(Canvas canvas, Rect r, double depth) {
    canvas.drawRect(
      r.inflate(depth * 0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = depth
        ..color = const Color(0x80000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, depth * 0.5),
    );
  }

  @override
  bool shouldRepaint(BoardBasePainter old) =>
      old.theme != theme || old.art != art;
}

/// Pre-rendered checkers, so that thirty of them cost thirty image blits.
class CheckerSprites {
  CheckerSprites(BoardTheme theme, this.diameter, double pixelRatio) {
    _images = [
      _render(theme.light, pixelRatio),
      _render(theme.dark, pixelRatio),
    ];
  }

  final double diameter;
  late final List<ui.Image> _images;

  static const _pad = 1.36;

  ui.Image _render(CheckerPaint c, double pixelRatio) {
    final px = (diameter * _pad * pixelRatio).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(px / _pad / 2);
    canvas.translate(_pad, _pad);
    canvas.drawCircle(
      const Offset(0.04, 0.13),
      0.97,
      Paint()
        ..color = const Color(0x8C000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.09),
    );
    const disc = Rect.fromLTRB(-1, -1, 1, 1);
    Color up(Color a, double t) => Color.lerp(a, Colors.white, t)!;
    Color down(Color a, double t) => Color.lerp(a, Colors.black, t)!;
    canvas.drawCircle(Offset.zero, 0.97, Paint()..color = c.edge);
    canvas.drawCircle(
      const Offset(0, -0.025),
      0.94,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [up(c.base, 0.22), c.base, down(c.base, 0.16)],
        ).createShader(disc),
    );
    // Turned grooves catch light on the far side and shade on the near one.
    for (final r in const [0.72, 0.44]) {
      canvas.drawCircle(
        const Offset(0, -0.025),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.07
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [down(c.base, 0.34), up(c.base, 0.28)],
          ).createShader(disc),
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(px, px);
    picture.dispose();
    return image;
  }

  void paint(Canvas canvas, int player, Offset at, {double scale = 1}) {
    final image = _images[player];
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCircle(center: at, radius: diameter / 2 * _pad * scale),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  void dispose() {
    for (final i in _images) {
      i.dispose();
    }
  }
}

class DieFace {
  const DieFace(this.player, this.index, this.count, this.value, this.used);

  final int player;
  final int index;
  final int count;
  final int value;
  final bool used;
}

/// Everything that changes during play. The board view fills this in.
class BoardScene {
  List<List<int>> counts = [[], []];
  List<({int player, Offset at, double lift, bool off})> loose = [];
  List<DieFace> dice = [];
  double diceT = 1;
  int diceSeed = 0;
  int cube = 0;
  int cubeOwner = -1;

  /// Slots, in the numbering of [actor], whose top checker may move.
  Set<int> movable = {};
  Set<int> targets = {};
  int? selected;
  int actor = 0;
  List<({Offset from, Offset to})> arrows = [];
}

class BoardPiecesPainter extends CustomPainter {
  BoardPiecesPainter(this.scene, this.g, this.theme, this.sprites, Listenable repaint)
    : super(repaint: repaint);

  final BoardScene scene;
  final BoardGeometry g;
  final BoardTheme theme;
  final CheckerSprites sprites;

  @override
  void paint(Canvas canvas, Size size) {
    _targets(canvas);
    for (var player = 0; player < 2; player++) {
      final counts = scene.counts[player];
      if (counts.isEmpty) continue;
      for (var i = 0; i < counts[kOff]; i++) {
        _slab(canvas, player, g.spot(player, kOff, i, counts[kOff]));
      }
      for (var slot = 1; slot <= kBar; slot++) {
        final n = counts[slot];
        for (var i = 0; i < n; i++) {
          sprites.paint(canvas, player, g.spot(player, slot, i, n));
        }
        if (n == 0) continue;
        final top = g.spot(player, slot, n - 1, n);
        if (n > (slot == kBar ? 4 : 5)) {
          _text(canvas, '$n', top, g.checker * 0.46,
              (player == 0 ? theme.light : theme.dark).label);
        }
        if (player == scene.actor) {
          final picked = scene.selected == slot;
          if (picked || scene.movable.contains(slot)) {
            canvas.drawCircle(
              top,
              g.checker * 0.49,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = g.checker * (picked ? 0.13 : 0.075)
                ..color = Tone.saffron.withValues(alpha: picked ? 1 : 0.85),
            );
          }
        }
      }
    }
    _cube(canvas);
    for (final d in scene.dice) {
      final at = g.dieSpot(d.player, d.index, d.count);
      paintDie(
        canvas,
        center: at,
        size: g.die,
        face: d.value,
        t: scene.diceT,
        from: at + Offset((d.player == 0 ? 1 : -1) * g.column * 3.2, g.inner.height * (0.16 + 0.05 * d.index)),
        seed: scene.diceSeed * 4 + d.index,
        used: d.used,
      );
    }
    for (final c in scene.loose) {
      if (c.off) {
        _slab(canvas, c.player, c.at);
      } else {
        sprites.paint(canvas, c.player, c.at, scale: 1 + 0.13 * c.lift);
      }
    }
    for (final a in scene.arrows) {
      _arrow(canvas, a.from, a.to);
    }
  }

  void _targets(Canvas canvas) {
    for (final t in scene.targets) {
      if (t == kOff) {
        final y = scene.actor == 0 ? g.tray.bottom : g.tray.top;
        final h = g.slab * kCheckers * (scene.actor == 0 ? -1 : 1);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromPoints(Offset(g.tray.left, y), Offset(g.tray.right, y + h)),
            Radius.circular(g.rim * 0.5),
          ),
          Paint()..color = Tone.saffron.withValues(alpha: 0.55),
        );
        continue;
      }
      final n = scene.counts[scene.actor][t];
      final at = g.spot(scene.actor, t, n, n + 1);
      canvas.drawCircle(at, g.checker * 0.44, Paint()..color = Tone.saffron.withValues(alpha: 0.42));
      canvas.drawCircle(
        at,
        g.checker * 0.44,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = g.checker * 0.07
          ..color = Tone.saffron,
      );
    }
  }

  /// A borne-off checker standing on its edge in the tray.
  void _slab(Canvas canvas, int player, Offset at) {
    final c = player == 0 ? theme.light : theme.dark;
    final r = Rect.fromCenter(center: at, width: g.tray.width * 0.86, height: g.slab * 0.88);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(g.slab * 0.25)),
      Paint()
        ..shader = LinearGradient(
          colors: [c.edge, c.base, c.base, c.edge],
          stops: const [0, 0.2, 0.75, 1],
        ).createShader(r),
    );
  }

  void _cube(Canvas canvas) {
    if (scene.cube == 0) return;
    final at = g.cubeCenter(scene.cubeOwner);
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: at, width: g.cube, height: g.cube),
      Radius.circular(g.cube * 0.18),
    );
    canvas.drawRRect(r.shift(Offset(0, g.cube * 0.07)), Paint()..color = const Color(0xFFB09A76));
    canvas.drawRRect(r, Paint()..color = const Color(0xFFF6ECD9));
    // A cube in the middle shows 64, as on a real board.
    final label = scene.cube == 1 ? '64' : '${scene.cube}';
    _text(canvas, label, at, g.cube * 0.56, const Color(0xFF3A2A1C));
  }

  void _text(Canvas canvas, String s, Offset at, double size, Color color) {
    final p = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Alegreya',
          fontWeight: FontWeight.w700,
          fontSize: size,
          height: 1,
          color: color,
          fontFeatures: const [ui.FontFeature.liningFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(canvas, at - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  void _arrow(Canvas canvas, Offset from, Offset to) {
    final d = to - from;
    if (d.distance < 1) return;
    final side = Offset(-d.dy, d.dx) / d.distance * math.min(d.distance * 0.18, g.checker);
    final mid = (from + to) / 2 + side;
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy);
    final dir = to - mid;
    final a = math.atan2(dir.dy, dir.dx), h = g.checker * 0.42;
    for (final s in const [-0.55, 0.55]) {
      path
        ..moveTo(to.dx, to.dy)
        ..lineTo(to.dx - h * math.cos(a + s), to.dy - h * math.sin(a + s));
    }
    for (final (w, c) in [(0.26, const Color(0xB3000000)), (0.15, Tone.saffron)]) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = g.checker * w
          ..color = c,
      );
    }
  }

  @override
  bool shouldRepaint(BoardPiecesPainter old) => true;
}
