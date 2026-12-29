import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../engine/board.dart';
import '../engine/cube.dart';
import '../engine/move_gen.dart';
import 'ai_service.dart';
import 'match_state.dart';

enum Sfx { dice, move, hit, bearOff, cube, win, lose }

/// One checker movement, for the board to animate.
class StepEvent {
  const StepEvent(this.id, this.player, this.from, this.to, this.hit, this.duration);

  final int id;
  final int player;
  final int from;
  final int to;
  final bool hit;
  final Duration duration;
}

enum Notice { noMoves, starts, doubleTaken }

/// The player-adjustable rules of interaction the controller needs.
class PlayPrefs {
  const PlayPrefs({
    this.autoRoll = false,
    this.autoForced = true,
    this.autoConfirm = false,
    this.pace = 1,
  });

  final bool autoRoll;
  final bool autoForced;
  final bool autoConfirm;

  /// Multiplies every delay; 0 runs instantly.
  final double pace;
}

class GameController extends ChangeNotifier {
  GameController(
    this.s, {
    required this.ai,
    this.prefs = _defaultPrefs,
    this.onSave,
    this.onGameOver,
    this.onSfx,
  }) : _gen = MoveGen(s.variant);

  static PlayPrefs _defaultPrefs() => const PlayPrefs();

  final MatchState s;
  final AiService ai;
  final PlayPrefs Function() prefs;
  final void Function(MatchState)? onSave;
  final void Function(MatchState)? onGameOver;
  final void Function(Sfx)? onSfx;
  final MoveGen _gen;

  List<Step> legal = const [];

  /// Dice the player has chosen to use second-first.
  bool diceSwapped = false;
  StepEvent? lastStep;
  int rollId = 0;
  Notice? notice;
  int noticePlayer = 0;
  List<Step>? hint;
  bool hintLoading = false;

  /// The engine finishes a race on the player's behalf.
  bool autoPlay = false;
  bool _undone = false;
  bool _dead = false;
  int _events = 0;
  final List<Future<void>> _reviews = [];

  bool get humanTurn => s.isHuman(s.turn) && !autoPlay;
  bool get canRoll => s.phase == Phase.roll && humanTurn;
  bool get canDouble => canRoll && s.canDouble(s.turn);
  bool get canMove => s.phase == Phase.move && humanTurn && legal.isNotEmpty;
  bool get canUndo =>
      s.phase == Phase.move && humanTurn && s.played.isNotEmpty;
  bool get canConfirm =>
      s.phase == Phase.move &&
      humanTurn &&
      legal.isEmpty &&
      s.played.isNotEmpty;
  bool get mustAnswerDouble =>
      s.phase == Phase.cubeOffer && s.isHuman(1 - s.turn);
  bool get canAutoPlay =>
      !autoPlay &&
      s.mode != GameMode.twoPlayers &&
      s.phase != Phase.gameOver &&
      s.phase != Phase.opening &&
      !hasContact(s.variant, s.boardFor(0));

  Future<void> begin() => _advance();

  Future<void> _pause(int ms) async {
    final pace = prefs().pace;
    if (pace > 0) {
      await Future<void>.delayed(
        Duration(milliseconds: (ms * pace).round()),
      );
    }
  }

  void _changed({bool save = false}) {
    if (_dead) return;
    if (save) onSave?.call(s);
    notifyListeners();
  }

  Future<void> _advance() async {
    if (_dead) return;
    switch (s.phase) {
      case Phase.opening:
        await _opening();
      case Phase.roll:
        await _beforeRoll();
      case Phase.cubeOffer:
        _changed();
        if (!s.isHuman(1 - s.turn)) await _aiAnswersDouble();
      case Phase.move:
        if (!humanTurn && s.played.isNotEmpty) {
          _rewindTo(0); // Resumed half-way through the engine's turn.
        }
        await _startMoves();
      case Phase.gameOver:
        _changed();
    }
  }

  Future<void> _opening() async {
    _changed();
    await _pause(350);
    while (!_dead) {
      final (a, b) = s.fair.roll(++s.rollCount);
      s.rolls.add(RollRecord(-1, a, b));
      s.d1 = a;
      s.d2 = b;
      rollId++;
      onSfx?.call(Sfx.dice);
      _changed();
      await _pause(1300);
      if (_dead) return;
      if (a == b) continue;
      s.turn = a > b ? 0 : 1;
      break;
    }
    if (_dead) return;
    notice = Notice.starts;
    noticePlayer = s.turn;
    if (s.variant == Variant.classic) {
      // The opening roll is played by whoever won it.
      _layDice();
      _changed(save: true);
      await _pause(700);
      await _startMoves();
    } else {
      s.phase = Phase.roll;
      _changed(save: true);
      await _pause(700);
      await _beforeRoll();
    }
  }

  void _layDice() {
    s.diceLeft = s.d1 == s.d2 ? List.filled(4, s.d1, growable: true) : [s.d1, s.d2];
    s.turnStart = [for (final b in s.sides) Int8List.fromList(b)];
    s.played = [];
    s.phase = Phase.move;
    diceSwapped = false;
    _undone = false;
  }

  CubeContext get _cubeContext => CubeContext(
    away: s.target - s.score[s.turn],
    opponentAway: s.target - s.score[1 - s.turn],
    cube: s.cube,
    ownsCube: s.cubeOwner == s.turn,
    crawford: s.crawford,
  );

  Future<void> _beforeRoll() async {
    _changed();
    if (humanTurn) {
      if (prefs().autoRoll && !s.canDouble(s.turn)) {
        await _pause(250);
        if (!_dead && canRoll) await roll();
      }
      return;
    }
    await _pause(300);
    if (_dead) return;
    if (!autoPlayingHuman && s.canDouble(s.turn)) {
      final advice = await ai.cube(s.variant, s.boardFor(s.turn), _cubeContext);
      if (_dead) return;
      if (advice.shouldDouble) return offerDouble();
    }
    await roll();
  }

  bool get autoPlayingHuman => autoPlay && s.isHuman(s.turn);

  Future<void> roll() async {
    if (_dead || s.phase != Phase.roll) return;
    notice = null;
    hint = null;
    final (a, b) = s.fair.roll(++s.rollCount);
    s.rolls.add(RollRecord(s.turn, a, b));
    s.d1 = a;
    s.d2 = b;
    _layDice();
    legal = const [];
    rollId++;
    onSfx?.call(Sfx.dice);
    _changed(save: true);
    await _pause(850);
    await _startMoves();
  }

  void _findLegal() {
    legal = _gen.legalSteps(
      s.boardFor(s.turn),
      s.diceLeft,
      headUsed: s.headUsed,
      headLimit: s.headLimit,
    );
  }

  Future<void> _startMoves() async {
    if (_dead) return;
    _findLegal();
    if (legal.isEmpty && s.played.isEmpty) {
      notice = Notice.noMoves;
      noticePlayer = s.turn;
      _changed();
      await _pause(1400);
      if (_dead) return;
      notice = null;
      return _endTurn();
    }
    if (humanTurn) {
      _changed();
      return _playForced();
    }
    final board = s.boardFor(s.turn);
    final steps = autoPlayingHuman
        ? await ai.hint(s.variant, board, s.d1, s.d2)
        : await ai.choose(s.variant, board, s.d1, s.d2, s.level);
    if (_dead) return;
    for (final step in steps) {
      if (_play(step)) return;
      await _pause(430);
      if (_dead) return;
    }
    await _pause(200);
    await _endTurn();
  }

  /// Applies [step]; returns true if it ended the game.
  bool _play(Step step) {
    final player = s.turn;
    final board = s.boardFor(player);
    final hit = applyStep(s.variant, board, step);
    s.setBoard(player, board);
    s.played.add(step);
    s.diceLeft.remove(step.die);
    hint = null;
    notice = null;
    lastStep = StepEvent(
      ++_events,
      player,
      step.from,
      step.to,
      hit,
      Duration(milliseconds: (380 * prefs().pace).round()),
    );
    onSfx?.call(
      hit ? Sfx.hit : (step.to == kOff ? Sfx.bearOff : Sfx.move),
    );
    if (board[kOff] == kCheckers) {
      _review();
      _finish(player, winValue(s.variant, board));
      return true;
    }
    if (humanTurn) _findLegal();
    _changed(save: true);
    return false;
  }

  Future<void> _playForced() async {
    if (!prefs().autoForced || _undone) return;
    while (humanTurn && s.phase == Phase.move && legal.length == 1) {
      final before = s.played.length;
      await _pause(380);
      if (_dead || _undone || s.phase != Phase.move) return;
      if (legal.length != 1 || s.played.length != before) return;
      if (_play(legal.single)) return;
    }
    await _maybeConfirm();
  }

  Future<void> _maybeConfirm() async {
    if (!prefs().autoConfirm || !canConfirm) return;
    final turnRoll = rollId, moves = s.played.length;
    await _pause(600);
    if (_dead || rollId != turnRoll || s.played.length != moves) return;
    if (canConfirm) await confirm();
  }

  /// Everywhere the checker on [from] can go this turn, with the steps needed.
  Map<int, List<Step>> destinations(int from) {
    final found = <int, List<Step>>{};
    void explore(Int8List board, List<int> dice, int head, int at, List<Step> path) {
      final steps = _gen.legalSteps(
        board,
        dice,
        headUsed: head,
        headLimit: s.headLimit,
      );
      for (final step in steps) {
        if (step.from != at) continue;
        final way = [...path, step];
        final old = found[step.to];
        if (old == null || way.length < old.length) found[step.to] = way;
        if (step.to == kOff) continue;
        final next = Int8List.fromList(board);
        applyStep(s.variant, next, step);
        explore(
          next,
          [...dice]..remove(step.die),
          head + (at == kHead ? 1 : 0),
          step.to,
          way,
        );
      }
    }

    if (canMove) {
      explore(s.boardFor(s.turn), s.diceLeft, s.headUsed, from, const []);
    }
    return found;
  }

  bool canMoveFrom(int from) => canMove && legal.any((m) => m.from == from);

  /// Moves the checker on [from] by the preferred die if that is legal,
  /// otherwise by the other one.
  bool quickMove(int from) {
    final options = [for (final m in legal) if (m.from == from) m];
    if (!canMove || options.isEmpty) return false;
    final first = diceSwapped ? s.d2 : s.d1;
    _humanPlay([
      options.firstWhere((m) => m.die == first, orElse: () => options.first),
    ]);
    return true;
  }

  bool moveTo(int from, int to) {
    final way = destinations(from)[to];
    if (way == null) return false;
    _humanPlay(way);
    return true;
  }

  void _humanPlay(List<Step> steps) {
    _undone = false;
    for (final step in steps) {
      if (_play(step)) return;
    }
    unawaited(_playForced());
  }

  void swapDice() {
    if (!canMove || s.diceLeft.length < 2 || s.d1 == s.d2) return;
    diceSwapped = !diceSwapped;
    _changed();
  }

  void _rewindTo(int count) {
    final keep = s.played.take(count).toList();
    s.sides = [for (final b in s.turnStart!) Int8List.fromList(b)];
    s.diceLeft = s.d1 == s.d2 ? List.filled(4, s.d1, growable: true) : [s.d1, s.d2];
    s.played = [];
    final board = s.boardFor(s.turn);
    for (final step in keep) {
      applyStep(s.variant, board, step);
      s.played.add(step);
      s.diceLeft.remove(step.die);
    }
    s.setBoard(s.turn, board);
    lastStep = null;
  }

  void undo() {
    if (!canUndo) return;
    _undone = true;
    _rewindTo(s.played.length - 1);
    hint = null;
    _findLegal();
    _changed(save: true);
  }

  Future<void> confirm() async {
    if (canConfirm) await _endTurn();
  }

  void _review() {
    final player = s.turn;
    final d1 = s.d1, d2 = s.d2;
    final before = s.boardFor(player, s.turnStart);
    final after = s.boardFor(player);
    final job = ai.review(s.variant, before, d1, d2, after).then((r) {
      s.luck[player] += r.luck;
      if (r.hadChoice) {
        s.errors[player] += r.error;
        s.decisions[player]++;
      }
    });
    _reviews.add(job);
  }

  Future<void> _endTurn() async {
    _review();
    s.turn = 1 - s.turn;
    s.phase = Phase.roll;
    s.diceLeft = [];
    s.played = [];
    s.turnStart = null;
    legal = const [];
    hint = null;
    _changed(save: true);
    await _beforeRoll();
  }

  Future<void> offerDouble() async {
    if (!s.canDouble(s.turn)) return;
    s.phase = Phase.cubeOffer;
    onSfx?.call(Sfx.cube);
    _changed(save: true);
    if (!s.isHuman(1 - s.turn)) await _aiAnswersDouble();
  }

  Future<void> _aiAnswersDouble() async {
    final advice = await ai.cube(s.variant, s.boardFor(s.turn), _cubeContext);
    await _pause(900);
    if (!_dead) await answerDouble(advice.shouldTake);
  }

  Future<void> answerDouble(bool take) async {
    if (s.phase != Phase.cubeOffer) return;
    if (!take) return _finish(s.turn, 1);
    s.cube *= 2;
    s.cubeOwner = 1 - s.turn;
    s.phase = Phase.roll;
    notice = Notice.doubleTaken;
    noticePlayer = 1 - s.turn;
    onSfx?.call(Sfx.cube);
    _changed(save: true);
    await _pause(700);
    await roll();
  }

  void resign() {
    if (s.phase == Phase.gameOver || s.phase == Phase.opening) return;
    final loser = s.mode == GameMode.twoPlayers ? s.turn : 0;
    _finish(1 - loser, 1);
  }

  void _finish(int player, int value) {
    s.finish(player, value);
    legal = const [];
    notice = null;
    autoPlay = false;
    onSfx?.call(s.isHuman(player) ? Sfx.win : Sfx.lose);
    _changed(save: true);
    Future.wait(_reviews).then((_) {
      _reviews.clear();
      if (_dead) return;
      onGameOver?.call(s);
      _changed(save: true);
    });
  }

  Future<void> nextGame() async {
    if (s.phase != Phase.gameOver || s.matchOver) return;
    s.startNextGame();
    lastStep = null;
    await _advance();
  }

  Future<void> startAutoPlay() async {
    if (!canAutoPlay) return;
    final waiting = humanTurn;
    autoPlay = true;
    hint = null;
    if (waiting && s.phase == Phase.move && s.played.isNotEmpty) _rewindTo(0);
    _changed();
    if (waiting && (s.phase == Phase.move || s.phase == Phase.roll)) {
      await _advance();
    }
  }

  /// Shows the engine's preferred play from the start of the turn.
  Future<bool> requestHint() async {
    if (s.phase != Phase.move || !humanTurn || hintLoading) return false;
    if (s.played.isNotEmpty) {
      _rewindTo(0);
      _undone = true;
    }
    hintLoading = true;
    notice = null; // It would cover the arrows.
    _findLegal();
    _changed();
    final asked = rollId;
    final steps = await ai.hint(s.variant, s.boardFor(s.turn), s.d1, s.d2);
    hintLoading = false;
    if (_dead) return false;
    final stillValid = asked == rollId && s.played.isEmpty && canMove;
    if (stillValid) hint = steps;
    _changed();
    return stillValid;
  }

  @override
  void dispose() {
    _dead = true;
    super.dispose();
  }
}
