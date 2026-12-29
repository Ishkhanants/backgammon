import 'dart:convert';
import 'dart:math';

import 'package:backgammon/engine/ai.dart';
import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/cube.dart';
import 'package:backgammon/engine/fair_dice.dart';
import 'package:backgammon/game/game_controller.dart';
import 'package:backgammon/game/match_state.dart';
import 'package:backgammon/services/review.dart';
import 'package:backgammon/services/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const instant = PlayPrefs(pace: 0);

Future<void> settle(bool Function() done) async {
  for (var i = 0; i < 100000 && !done(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(done(), isTrue, reason: 'never settled');
}

void main() {
  group('fair dice', () {
    test('are reproducible from the seed and uniform', () {
      final a = FairDice('00112233445566778899aabbccddeeff');
      final b = FairDice(a.seed);
      final faces = List.filled(7, 0);
      var doubles = 0;
      const n = 36000;
      for (var i = 1; i <= n; i++) {
        final r = a.roll(i);
        expect(b.roll(i), r);
        faces[r.$1]++;
        faces[r.$2]++;
        if (r.$1 == r.$2) doubles++;
      }
      for (var f = 1; f <= 6; f++) {
        expect(faces[f] / (2 * n), closeTo(1 / 6, 0.006));
      }
      expect(doubles / n, closeTo(1 / 6, 0.008));
    });

    test('commitment is the SHA-256 of the seed', () {
      expect(
        FairDice('abc').commitment,
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('daily dice depend only on the date', () {
      final a = FairDice.daily(DateTime(2026, 12, 25, 1));
      expect(a.seed, FairDice.daily(DateTime(2026, 12, 25, 23)).seed);
      expect(a.seed, isNot(FairDice.daily(DateTime(2026, 12, 26)).seed));
    });
  });

  group('cube', () {
    List<double> p(double w) => [w, 0, 0, 0, 0];
    CubeContext at(int a, int b, {int cube = 1, bool owns = false}) =>
        CubeContext(away: a, opponentAway: b, cube: cube, ownsCube: owns, crawford: false);

    test('doubling window at an even score', () {
      expect(adviseCube(p(0.55), at(7, 7)).shouldDouble, isFalse);
      expect(adviseCube(p(0.74), at(7, 7)).shouldDouble, isTrue);
      expect(adviseCube(p(0.70), at(7, 7)).shouldTake, isTrue);
      expect(adviseCube(p(0.90), at(7, 7)).shouldTake, isFalse);
    });

    test('a dead cube is never turned; a post-Crawford trailer always doubles', () {
      expect(adviseCube(p(0.7), at(1, 3)).shouldDouble, isFalse);
      expect(adviseCube(p(0.4), at(3, 1)).shouldDouble, isTrue);
    });

    test('match equity is symmetric and monotonic', () {
      for (var a = 1; a <= 7; a++) {
        for (var b = 1; b <= 7; b++) {
          expect(matchEquity(a, b) + matchEquity(b, a), closeTo(1, 1e-9));
          expect(matchEquity(a, b), greaterThan(matchEquity(a + 1, b)));
        }
      }
    });
  });

  for (final v in Variant.values) {
    test('$v: a 5-point match plays to the end and survives save/restore', () async {
      final s = MatchState(
        variant: v,
        mode: GameMode.computer,
        level: AiLevel.easy,
        target: 5,
        dice: FairDice('match-$v'),
      );
      final rnd = Random(5);
      final ai = testAi();
      var finished = 0;
      final c = GameController(
        s,
        ai: ai,
        prefs: () => instant,
        onSave: (m) {
          final text = jsonEncode(m.toJson());
          final copy = MatchState.fromJson(jsonDecode(text) as Map<String, dynamic>);
          expect(jsonEncode(copy.toJson()), text);
          for (final side in m.sides) {
            expect(side.reduce((a, b) => a + b), kCheckers);
          }
        },
        onGameOver: (_) => finished++,
      );
      c.begin();
      var games = 0;
      while (true) {
        await settle(() => c.canRoll || c.canMove || c.canConfirm ||
            c.mustAnswerDouble || (s.phase == Phase.gameOver && finished > games));
        if (s.phase == Phase.gameOver) {
          games++;
          expect(s.pointsWon, greaterThan(0));
          if (s.matchOver) break;
          c.nextGame();
        } else if (c.mustAnswerDouble) {
          c.answerDouble(rnd.nextBool());
        } else if (c.canConfirm) {
          if (rnd.nextInt(4) == 0) {
            c.undo();
          } else {
            c.confirm();
          }
        } else if (c.canMove) {
          final m = c.legal[rnd.nextInt(c.legal.length)];
          expect(c.destinations(m.from).keys, contains(m.to));
          expect(c.moveTo(m.from, m.to), isTrue);
        } else if (c.canDouble && rnd.nextInt(6) == 0) {
          c.offerDouble();
        } else {
          c.roll();
        }
      }
      expect(max(s.score[0], s.score[1]), greaterThanOrEqualTo(5));
      c.dispose();
    });
  }

  test('undo restores the position and dice exactly', () async {
    final s = MatchState(
      variant: Variant.classic,
      mode: GameMode.twoPlayers,
      level: AiLevel.easy,
      target: 1,
      dice: FairDice('undo'),
    );
    final c = GameController(s, ai: testAi(), prefs: () => const PlayPrefs(pace: 0, autoForced: false));
    c.begin();
    await settle(() => c.canMove);
    final before = jsonEncode(s.sides);
    final dice = [...s.diceLeft];
    while (c.canMove) {
      c.quickMove(c.legal.first.from);
    }
    expect(jsonEncode(s.sides), isNot(before));
    while (c.canUndo) {
      c.undo();
    }
    expect(jsonEncode(s.sides), before);
    expect(s.diceLeft, dice);
    c.dispose();
  });

  group('store', () {
    test('ratings, records and unlock counters', () async {
      final store = await testStore();
      final s = MatchState(variant: Variant.classic, mode: GameMode.computer, level: AiLevel.hard, target: 1)
        ..rolls = const [RollRecord(-1, 3, 1), RollRecord(0, 6, 6), RollRecord(1, 2, 1)]
        ..finish(0, 1);
      final change = store.recordGame(s);
      expect(change, greaterThan(12));
      expect(store.rating, 1000 + change);
      expect(store.totalWins, 1);
      expect(store.myDice.doubles, 1);
      expect(store.theirDice.rolls, 1);
    });

    test('daily streak grows on consecutive days and lapses after a gap', () async {
      final store = await testStore();
      void play(DateTime d) => store.recordGame(
        MatchState(variant: Variant.classic, mode: GameMode.daily, level: AiLevel.medium, target: 1)..finish(1, 1),
        now: d,
      );
      play(DateTime(2026, 2, 27));
      play(DateTime(2026, 2, 28));
      play(DateTime(2026, 3, 1));
      expect(store.dailyStreak, 3);
      play(DateTime(2026, 3, 1, 12));
      expect(store.dailyStreak, 3);
      expect(store.currentDailyStreak(DateTime(2026, 3, 3)), 0);
      play(DateTime(2026, 3, 3));
      expect(store.dailyStreak, 1);
      expect(store.bestDaily, 3);
    });

    test('a rating is asked for once, after five match wins', () async {
      final store = await testStore();
      store.update(() => store.unlockWins = 4);
      await askForReview(store);
      expect(store.reviewAsked, isFalse);
      store.update(() => store.unlockWins = 5);
      await askForReview(store);
      expect(store.reviewAsked, isTrue);
    });

    test('hints: daily allowance first, then earned ones', () async {
      final store = await testStore();
      final day = DateTime(2026, 5, 1);
      for (var i = 0; i < Store.freeHintsPerDay; i++) {
        store.spendHint(day);
      }
      expect(store.hintsLeft(day), 0);
      store.addBonusHints(2);
      store.spendHint(day);
      expect(store.hintsLeft(day), 1);
      expect(store.hintsLeft(DateTime(2026, 5, 2)), Store.freeHintsPerDay + 1);
    });
  });
}
