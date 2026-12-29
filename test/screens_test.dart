// Smoke-tests the game screen at phone, small-phone, landscape and tablet sizes.
// With SHOTS=<dir> in the environment it also saves what it drew as PNGs.

import 'dart:typed_data';

import 'package:backgammon/engine/ai.dart';
import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/fair_dice.dart';
import 'package:backgammon/game/match_state.dart';
import 'package:backgammon/ui/game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

MatchState match(Variant v, {int target = 3, GameMode mode = GameMode.computer}) => MatchState(
  variant: v,
  mode: mode,
  level: AiLevel.medium,
  target: target,
  dice: FairDice('screens-1'),
);

/// Lets the game run until the player at the bottom has a move to make.
Future<void> untilMyMove(WidgetTester tester) async {
  for (var i = 0; i < 400; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    final roll = find.widgetWithText(FilledButton, 'Roll').hitTestable();
    if (roll.evaluate().isNotEmpty) await tester.tap(roll);
    if (find.text('Undo').hitTestable().evaluate().isNotEmpty) break;
  }
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(loadFonts);
  setUp(resetApp);

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('game on $name', (tester) async {
      await show(tester, size, GameScreen(match: match(Variant.classic)));
      await untilMyMove(tester);
      await shot(tester, 'game_$name');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('long nardy in Armenian', (tester) async {
    store.update(() {
      store.language = 'hy';
      store.boardId = 'tuff';
    });
    await show(tester, sizes['phone']!, GameScreen(match: match(Variant.nardy, target: 1)));
    await tester.pump(const Duration(seconds: 5));
    await shot(tester, 'nardy_phone');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('hint, then the offer once hints run out', (tester) async {
    await show(tester, sizes['phone']!, GameScreen(match: match(Variant.classic)));
    await untilMyMove(tester);
    for (var left = 3; left > 0; left--) {
      await tester.tap(find.text('Hint ($left)'));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(store.hintsLeft(), 0);
    await tester.tap(find.text('Hint (0)'));
    await tester.pumpAndSettle();
    expect(find.text('No hints left today'), findsOneWidget);
    await tester.tap(find.text('Watch an ad for 3 hints'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('No ad is available'), findsOneWidget);
    expect(store.hintsLeft(), 0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('game over', (tester) async {
    final m = match(Variant.classic)
      ..phase = Phase.move
      ..turn = 0
      ..d1 = 2
      ..d2 = 1
      ..diceLeft = [2, 1];
    m.sides[0].fillRange(0, 26, 0);
    m.sides[0][0] = 14;
    m.sides[0][1] = 1;
    m.sides[1].fillRange(0, 26, 0);
    m.sides[1][6] = 15;
    m.turnStart = [for (final b in m.sides) Int8List.fromList(b)];
    await show(tester, sizes['phone']!, GameScreen(match: m));
    await tester.pump(const Duration(seconds: 1));
    final board = tester.getRect(find.byType(CustomPaint).last);
    await tester.tapAt(board.bottomRight - Offset(board.width * 0.13, 20));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot(tester, 'over_phone');
    expect(find.text('You win'), findsOneWidget);
    expect(find.text('Gammon, 2 points'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
