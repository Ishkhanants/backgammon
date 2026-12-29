import 'dart:typed_data';

import '../engine/ai.dart';
import '../engine/board.dart';
import '../engine/fair_dice.dart';
import '../engine/move_gen.dart';

enum GameMode { computer, twoPlayers, daily }

enum Phase {
  /// Deciding who starts.
  opening,

  /// The player on turn may double or roll.
  roll,

  /// The player on turn has doubled; the other must answer.
  cubeOffer,

  /// Dice are on the table.
  move,

  /// The game is over; the match may continue.
  gameOver,
}

class RollRecord {
  const RollRecord(this.player, this.d1, this.d2);

  /// Who rolled, or -1 for the opening roll-off.
  final int player;
  final int d1;
  final int d2;
}

/// Everything about a match in progress. Player 0 is the device owner (light
/// checkers, home at the bottom right); player 1 is the opponent.
class MatchState {
  MatchState({
    required this.variant,
    required this.mode,
    required this.level,
    required this.target,
    FairDice? dice,
  }) : fair = dice ?? FairDice.random(),
       sides = _split(variant);

  MatchState._raw({
    required this.variant,
    required this.mode,
    required this.level,
    required this.target,
    required this.fair,
    required this.sides,
  });

  final Variant variant;
  final GameMode mode;
  final AiLevel level;

  /// Points needed to win the match.
  final int target;

  FairDice fair;

  /// Checker counts per player, each in that player's own numbering.
  List<Int8List> sides;
  List<int> score = [0, 0];
  Phase phase = Phase.opening;
  int turn = 0;
  int d1 = 0, d2 = 0;
  List<int> diceLeft = [];
  List<Step> played = [];
  List<Int8List>? turnStart;
  int cube = 1;

  /// Who may double next: a player, or -1 while the cube is in the middle.
  int cubeOwner = -1;
  bool crawford = false;
  bool crawfordDone = false;
  int rollCount = 0;
  List<RollRecord> rolls = [];
  int winner = -1;
  int pointsWon = 0;

  /// Equity given away and lucky/unlucky dice so far, for the summary.
  List<double> errors = [0, 0];
  List<double> luck = [0, 0];
  List<int> decisions = [0, 0];

  static List<Int8List> _split(Variant v) {
    final b = initialBoard(v);
    return [b.sublist(0, kSide), b.sublist(0, kSide)];
  }

  bool get matchOver => score[0] >= target || score[1] >= target;
  bool isHuman(int player) => player == 0 || mode == GameMode.twoPlayers;
  bool get usesCube => variant == Variant.classic && target > 1;

  bool canDouble(int player) =>
      usesCube &&
      !crawford &&
      phase == Phase.roll &&
      turn == player &&
      cube < 64 &&
      (cubeOwner == -1 || cubeOwner == player) &&
      score[player] + cube < target;

  /// The board as [player] sees it.
  Int8List boardFor(int player, [List<Int8List>? from]) {
    final s = from ?? sides;
    return Int8List(kBoardLen)
      ..setAll(0, s[player])
      ..setAll(kSide, s[1 - player]);
  }

  void setBoard(int player, Int8List b) {
    sides = player == 0
        ? [b.sublist(0, kSide), b.sublist(kSide)]
        : [b.sublist(kSide), b.sublist(0, kSide)];
  }

  int pips(int player) => pipCount(boardFor(player));

  int get headLimit => MoveGen.headLimitFor(
    variant,
    boardFor(turn, turnStart),
    d1,
    d2,
  );

  int get headUsed => played.where((s) => s.from == kHead).length;

  void startNextGame() {
    final leaderAtMatchPoint =
        score[0] == target - 1 || score[1] == target - 1;
    crawford = usesCube && leaderAtMatchPoint && !crawfordDone;
    if (crawford) crawfordDone = true;
    fair = FairDice.random();
    sides = _split(variant);
    phase = Phase.opening;
    diceLeft = [];
    played = [];
    turnStart = null;
    d1 = d2 = 0;
    cube = 1;
    cubeOwner = -1;
    rollCount = 0;
    rolls = [];
    winner = -1;
    pointsWon = 0;
  }

  void finish(int player, int value) {
    winner = player;
    pointsWon = value * cube;
    score[player] += pointsWon;
    phase = Phase.gameOver;
    diceLeft = [];
  }

  Map<String, dynamic> toJson() => {
    'v': 1,
    'variant': variant.name,
    'mode': mode.name,
    'level': level.name,
    'target': target,
    'seed': fair.seed,
    'sides': sides,
    'score': score,
    'phase': phase.name,
    'turn': turn,
    'dice': [d1, d2],
    'left': diceLeft,
    'played': [
      for (final s in played) [s.from, s.die],
    ],
    'start': turnStart,
    'cube': cube,
    'owner': cubeOwner,
    'crawford': [crawford, crawfordDone],
    'rollCount': rollCount,
    'rolls': [
      for (final r in rolls) [r.player, r.d1, r.d2],
    ],
    'winner': winner,
    'points': pointsWon,
    'errors': errors,
    'luck': luck,
    'decisions': decisions,
  };

  factory MatchState.fromJson(Map<String, dynamic> j) {
    List<int> ints(Object? o) => (o! as List).cast<int>().toList();
    List<double> doubles(Object? o) =>
        [for (final n in o! as List) (n as num).toDouble()];
    List<Int8List> boards(Object? o) => [
      for (final s in o! as List) Int8List.fromList((s as List).cast<int>()),
    ];
    final dice = ints(j['dice']);
    final flags = (j['crawford'] as List).cast<bool>();
    return MatchState._raw(
        variant: Variant.values.byName(j['variant'] as String),
        mode: GameMode.values.byName(j['mode'] as String),
        level: AiLevel.values.byName(j['level'] as String),
        target: j['target'] as int,
        fair: FairDice(j['seed'] as String),
        sides: boards(j['sides']),
      )
      ..score = ints(j['score'])
      ..phase = Phase.values.byName(j['phase'] as String)
      ..turn = j['turn'] as int
      ..d1 = dice[0]
      ..d2 = dice[1]
      ..diceLeft = ints(j['left'])
      ..played = [
        for (final s in j['played'] as List)
          Step((s as List)[0] as int, s[1] as int),
      ]
      ..turnStart = j['start'] == null ? null : boards(j['start'])
      ..cube = j['cube'] as int
      ..cubeOwner = j['owner'] as int
      ..crawford = flags[0]
      ..crawfordDone = flags[1]
      ..rollCount = j['rollCount'] as int
      ..rolls = [
        for (final r in j['rolls'] as List)
          RollRecord((r as List)[0] as int, r[1] as int, r[2] as int),
      ]
      ..winner = j['winner'] as int
      ..pointsWon = j['points'] as int
      ..errors = doubles(j['errors'])
      ..luck = doubles(j['luck'])
      ..decisions = ints(j['decisions']);
  }
}
