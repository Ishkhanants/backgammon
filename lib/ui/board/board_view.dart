import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../engine/board.dart';
import '../../game/game_controller.dart';
import '../../game/match_state.dart';
import 'board_painter.dart';
import 'board_theme.dart';
import 'geometry.dart';

/// Picks a board size that suits the space: tall on phones, wide on tablets.
Size boardSizeFor(BoxConstraints box) {
  final w = box.maxWidth, h = box.maxHeight;
  if (w <= h) {
    final width = math.min(w, h / 0.86);
    return Size(width, math.min(h, width * 1.22));
  }
  final height = math.min(h, w / 1.0);
  return Size(math.min(w, height * 1.5), height);
}

class _Flight {
  _Flight(this.player, this.dest, this.points, this.start, this.length);

  final int player;
  int dest;
  final List<Offset> points;
  final int start;
  int length;

  int get end => start + length;

  Offset at(int now) {
    final t = ((now - start) / math.max(1, length)).clamp(0.0, 1.0);
    final eased = Curves.easeInOutCubic.transform(t) * (points.length - 1);
    final i = eased.floor().clamp(0, points.length - 2);
    return Offset.lerp(points[i], points[i + 1], eased - i)!;
  }

  double lift(int now) =>
      math.sin(((now - start) / math.max(1, length)).clamp(0.0, 1.0) * math.pi);
}

/// The live board: draws the game and turns touches into moves.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.controller,
    required this.theme,
    required this.oneTap,
    required this.pace,
  });

  final GameController controller;
  final BoardTheme theme;
  final bool oneTap;
  final double pace;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> with SingleTickerProviderStateMixin {
  final _scene = BoardScene();
  final _repaint = ValueNotifier(0);
  final _clock = Stopwatch()..start();
  late final Ticker _ticker = createTicker((_) => _frame());
  final List<_Flight> _flights = [];
  BoardGeometry? _g;
  CheckerSprites? _sprites;
  BoardArt? _art;
  int _seenStep = 0;
  int _seenRoll = 0;
  int _rollStart = -100000;
  int? _selected;
  int? _dragFrom;
  Offset? _dragAt;
  Map<int, dynamic> _dragTargets = {};

  GameController get c => widget.controller;
  MatchState get s => c.s;
  int get _now => _clock.elapsedMilliseconds;
  int get _rollLength => math.max(1, (720 * widget.pace).round());

  @override
  void initState() {
    super.initState();
    _seenStep = c.lastStep?.id ?? 0;
    _seenRoll = c.rollId;
    c.addListener(_changed);
    _loadArt();
  }

  @override
  void didUpdateWidget(BoardView old) {
    super.didUpdateWidget(old);
    if (old.controller != c) {
      old.controller.removeListener(_changed);
      c.addListener(_changed);
      _flights.clear();
      _seenStep = c.lastStep?.id ?? 0;
      _seenRoll = c.rollId;
    }
    if (old.theme != widget.theme) _loadArt();
    _refresh();
  }

  Future<void> _loadArt() async {
    final theme = widget.theme;
    final art = await BoardArt.load(theme);
    if (mounted && theme == widget.theme) setState(() => _art = art);
  }

  @override
  void dispose() {
    c.removeListener(_changed);
    _ticker.dispose();
    _sprites?.dispose();
    _repaint.dispose();
    super.dispose();
  }

  void _changed() {
    final e = c.lastStep;
    if (e == null) {
      _flights.clear();
      _seenStep = 0;
    } else if (e.id != _seenStep) {
      _seenStep = e.id;
      _fly(e);
    }
    if (c.rollId != _seenRoll) {
      _seenRoll = c.rollId;
      _rollStart = _now;
    }
    if (!c.canMove) {
      _selected = null;
      _dragFrom = null;
    }
    _refresh();
  }

  void _fly(StepEvent e) {
    final g = _g;
    if (g == null) return;
    final counts = s.sides[e.player];
    final n = counts[e.to];
    final end = g.spot(e.player, e.to, n - 1, n);
    var ms = e.duration.inMilliseconds;
    _Flight? moving;
    for (final f in _flights) {
      if (f.player == e.player && f.dest == e.from && f.end > _now) moving = f;
    }
    final int lands;
    if (moving != null && s.isHuman(e.player)) {
      moving
        ..points.add(end)
        ..dest = e.to
        ..length += (ms * 0.6).round();
      lands = moving.end;
    } else {
      final before = counts[e.from] + 1;
      var start = g.spot(e.player, e.from, before - 1, before);
      if (_dragAt != null && _dragFrom == e.from) {
        start = _dragAt!;
        ms = (ms * 0.4).round();
      }
      _dragAt = null;
      _dragFrom = null;
      _flights.add(_Flight(e.player, e.to, [start, end], _now, ms));
      lands = _now + ms;
    }
    if (e.hit) {
      final victim = 1 - e.player;
      final from = g.spot(victim, mirrorPoint(s.variant, e.to), 0, 1);
      final bar = s.sides[victim][kBar];
      _flights.add(
        _Flight(victim, kBar, [from, g.spot(victim, kBar, bar - 1, bar)], lands, e.duration.inMilliseconds),
      );
    }
  }

  bool get _busy =>
      _flights.isNotEmpty || _now - _rollStart < _rollLength;

  void _frame() {
    _flights.removeWhere((f) => f.end <= _now);
    _refresh();
    if (!_busy && _ticker.isActive) _ticker.stop();
  }

  void _refresh() {
    if (!mounted) return;
    final g = _g;
    if (g == null) return;
    final now = _now;
    _flights.removeWhere((f) => f.end <= now);
    final counts = [
      for (final side in s.sides) [for (final n in side) n],
    ];
    for (final f in _flights) {
      counts[f.player][f.dest]--;
    }
    final dragging = _dragFrom != null && _dragAt != null;
    if (dragging) counts[s.turn][_dragFrom!]--;
    for (final side in counts) {
      for (var i = 0; i < side.length; i++) {
        if (side[i] < 0) side[i] = 0;
      }
    }
    _scene
      ..counts = counts
      ..loose = [
        for (final f in _flights)
          (
            player: f.player,
            at: f.at(now),
            lift: f.lift(now),
            off: f.dest == kOff && now > f.start + f.length * 0.85,
          ),
        if (dragging) (player: s.turn, at: _dragAt!, lift: 1.0, off: false),
      ]
      ..dice = _dice()
      ..diceT = ((now - _rollStart) / _rollLength).clamp(0.0, 1.0)
      ..diceSeed = s.rollCount
      ..cube = s.usesCube ? s.cube : 0
      ..cubeOwner = s.cubeOwner
      ..actor = s.turn
      ..selected = dragging ? null : _selected
      ..movable = c.canMove && !dragging && c.hint == null
          ? {for (final m in c.legal) m.from}
          : {}
      ..targets = dragging
          ? _dragTargets.keys.toSet()
          : (_selected != null ? c.destinations(_selected!).keys.toSet() : {})
      ..arrows = _hintArrows(g);
    _repaint.value++;
    if (_busy && !_ticker.isActive) _ticker.start();
  }

  List<DieFace> _dice() {
    if (s.d1 == 0) return const [];
    if (s.phase == Phase.opening) {
      return [DieFace(0, 0, 1, s.d1, false), DieFace(1, 0, 1, s.d2, false)];
    }
    if (s.phase != Phase.move) return const [];
    if (s.d1 == s.d2) {
      final used = 4 - s.diceLeft.length;
      return [
        for (var i = 0; i < 4; i++) DieFace(s.turn, i, 4, s.d1, i < used),
      ];
    }
    final order = c.diceSwapped ? [s.d2, s.d1] : [s.d1, s.d2];
    return [
      for (var i = 0; i < 2; i++)
        DieFace(s.turn, i, 2, order[i], !s.diceLeft.contains(order[i])),
    ];
  }

  List<({Offset from, Offset to})> _hintArrows(BoardGeometry g) {
    final hint = c.hint;
    if (hint == null) return const [];
    final mine = [...s.sides[s.turn]];
    final out = <({Offset from, Offset to})>[];
    for (final step in hint) {
      final n = mine[step.from], m = mine[step.to];
      out.add((
        from: g.spot(s.turn, step.from, n - 1, n),
        to: g.spot(s.turn, step.to, m, m + 1),
      ));
      mine[step.from]--;
      mine[step.to]++;
    }
    return out;
  }

  int _own(int slot) => s.turn == 0 || slot == kOff || slot == kBar
      ? slot
      : mirrorPoint(s.variant, slot);

  void _tap(Offset at) {
    final g = _g!;
    if (c.canRoll) {
      if (g.hitsDice(at, s.turn, 4)) c.roll();
      return;
    }
    if (s.phase != Phase.move || !c.humanTurn) return;
    if (g.hitsDice(at, s.turn, s.d1 == s.d2 ? 4 : 2)) {
      c.canConfirm ? c.confirm() : c.swapDice();
      return;
    }
    final hit = g.hit(at);
    if (hit == null) return;
    final slot = _own(hit);
    final picked = _selected;
    _selected = null;
    if (picked != null && picked != slot && c.moveTo(picked, slot)) return;
    if (c.canMoveFrom(slot)) {
      if (widget.oneTap) {
        c.quickMove(slot);
      } else if (picked != slot) {
        _selected = slot;
      }
    }
    _refresh();
  }

  void _dragStart(Offset at) {
    if (!c.canMove) return;
    final hit = _g!.hit(at);
    if (hit == null) return;
    final slot = _own(hit);
    if (!c.canMoveFrom(slot)) return;
    _selected = null;
    _dragFrom = slot;
    _dragAt = at;
    _dragTargets = c.destinations(slot);
    _refresh();
  }

  void _dragMove(Offset at) {
    if (_dragFrom == null) return;
    // Held slightly above the finger so it stays visible.
    _dragAt = at - Offset(0, _g!.checker * 0.7);
    _refresh();
  }

  void _dragEnd() {
    final from = _dragFrom, at = _dragAt, g = _g!;
    if (from == null || at == null) return;
    int? best;
    var bestDistance = g.checker * 1.7;
    for (final to in _dragTargets.keys) {
      final n = s.sides[s.turn][to];
      final spot = g.spot(s.turn, to, n, n + 1);
      // Anywhere along the point counts, so only sideways distance matters
      // once the checker is in the right half of the board.
      final sameHalf = (spot.dy < g.inner.center.dy) == (at.dy < g.inner.center.dy);
      final d = to == kOff || sameHalf ? (spot.dx - at.dx).abs() : (spot - at).distance;
      if (d < bestDistance) {
        bestDistance = d;
        best = to;
      }
    }
    if (best == null || !c.moveTo(from, best)) {
      _dragFrom = null;
      _dragAt = null;
      _refresh();
    }
  }

  void _dragCancel() {
    _dragFrom = null;
    _dragAt = null;
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final ratio = MediaQuery.devicePixelRatioOf(context);
        if (_g?.size != size || _g?.variant != s.variant) {
          _g = BoardGeometry(s.variant, size);
          _flights.clear();
        }
        final g = _g!;
        _sprites?.dispose();
        _sprites = CheckerSprites(widget.theme, g.checker, ratio);
        _refresh();
        final art = _art;
        if (art == null) return const SizedBox.expand();
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _tap(d.localPosition),
          onPanStart: (d) => _dragStart(d.localPosition),
          onPanUpdate: (d) => _dragMove(d.localPosition),
          onPanEnd: (_) => _dragEnd(),
          onPanCancel: _dragCancel,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(painter: BoardBasePainter(widget.theme, art)),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: BoardPiecesPainter(_scene, g, widget.theme, _sprites!, _repaint),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A still board, for the home screen and the board picker.
class BoardPicture extends StatefulWidget {
  const BoardPicture({super.key, required this.theme, this.sides, this.dice});

  final BoardTheme theme;
  final List<List<int>>? sides;
  final (int, int)? dice;

  @override
  State<BoardPicture> createState() => _BoardPictureState();
}

class _BoardPictureState extends State<BoardPicture> {
  BoardArt? _art;
  CheckerSprites? _sprites;
  static final _still = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(BoardPicture old) {
    super.didUpdateWidget(old);
    if (old.theme != widget.theme) _load();
  }

  Future<void> _load() async {
    final theme = widget.theme;
    final art = await BoardArt.load(theme);
    if (mounted && theme == widget.theme) setState(() => _art = art);
  }

  @override
  void dispose() {
    _sprites?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = _art;
    if (art == null) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, box) {
        final g = BoardGeometry(Variant.classic, box.biggest);
        _sprites?.dispose();
        _sprites = CheckerSprites(
          widget.theme,
          g.checker,
          MediaQuery.devicePixelRatioOf(context),
        );
        final start = initialBoard(Variant.classic);
        final scene = BoardScene()
          ..counts = widget.sides ??
              [start.sublist(0, kSide), start.sublist(kSide)];
        if (widget.dice case (final a, final b)) {
          scene.dice = [DieFace(0, 0, 2, a, false), DieFace(0, 1, 2, b, false)];
        }
        return RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: BoardBasePainter(widget.theme, art)),
              CustomPaint(
                painter: BoardPiecesPainter(scene, g, widget.theme, _sprites!, _still),
              ),
            ],
          ),
        );
      },
    );
  }
}
