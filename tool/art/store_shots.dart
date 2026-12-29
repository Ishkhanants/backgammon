// Draws the Play Store screenshots (1080x1920) and feature graphic (1024x500).
//
//   SHOTS=store/graphics flutter test --no-pub tool/art/store_shots.dart
//   python tool/art/make_assets.py graphics
//
// Armenian needs a Roboto with its letters, made by armenian_test_font.py: put the
// folder in ARMENIAN_FONTS, or Armenian is left out.
import 'dart:io';
import 'dart:typed_data';

import 'package:backgammon/engine/ai.dart';
import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/fair_dice.dart';
import 'package:backgammon/game/match_state.dart';
import 'package:backgammon/ui/board/board_theme.dart';
import 'package:backgammon/ui/board/board_view.dart';
import 'package:backgammon/ui/fair_dice_sheet.dart';
import 'package:backgammon/ui/game_screen.dart';
import 'package:backgammon/ui/look.dart';
import 'package:backgammon/ui/stats_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/helpers.dart';

const _middle = [
  {6: 4, 8: 2, 4: 2, 5: 2, 7: 2, 13: 2, 21: 1},
  {6: 4, 8: 3, 5: 2, 10: 1, 13: 3, 24: 2},
];
const _nardy = [
  {24: 5, 20: 1, 19: 2, 18: 2, 17: 2, 16: 1, 15: 1, 13: 1},
  {24: 6, 21: 1, 19: 2, 18: 1, 17: 2, 16: 2, 14: 1},
];

MatchState _position(Variant v, List<Map<int, int>> men, int d1, int d2) {
  final m = MatchState(
    variant: v,
    mode: GameMode.computer,
    level: AiLevel.hard,
    target: v == Variant.classic ? 5 : 1,
    dice: FairDice('5b0e93d1c47a4f6e8a2d71f09c36be58'),
  );
  for (final (i, side) in men.indexed) {
    m.sides[i].fillRange(0, 26, 0);
    side.forEach((point, n) => m.sides[i][point] = n);
  }
  return m
    ..phase = Phase.move
    ..d1 = d1
    ..d2 = d2
    ..diceLeft = [d1, d2]
    ..score = v == Variant.classic ? [2, 1] : [0, 0]
    ..turnStart = [for (final b in m.sides) Int8List.fromList(b)];
}

void main() {
  final armenian = Platform.environment['ARMENIAN_FONTS'];
  setUpAll(() async {
    await loadFonts(roboto: armenian);
    final mono = File('C:/Windows/Fonts/consola.ttf');
    if (mono.existsSync()) {
      await (FontLoader('monospace')
            ..addFont(mono.readAsBytes().then(ByteData.sublistView)))
          .load();
    }
  });
  setUp(resetApp);

  const phone = Size(432, 768);

  Future<void> snap(WidgetTester tester, String name, Widget screen, {bool hint = false}) async {
    await show(tester, phone, screen);
    await tester.pump(const Duration(seconds: 1));
    if (hint) {
      await tester.tap(find.byType(OutlinedButton).last);
      await tester.pump(const Duration(milliseconds: 200));
    }
    await shot(tester, name, scale: 2.5);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  for (final language in ['en', 'ru', 'tr', if (armenian != null) 'hy']) {
    testWidgets('screenshots in $language', (tester) async {
      store.update(() => store.language = language);
      await snap(
        tester,
        'phone_${language}_1_game',
        GameScreen(match: _position(Variant.classic, _middle, 6, 3)),
      );
      store.update(() => store.boardId = 'tuff');
      await snap(
        tester,
        'phone_${language}_2_nardy',
        GameScreen(match: _position(Variant.nardy, _nardy, 5, 4)),
      );
      store.update(() => store.boardId = 'emerald');
      await snap(
        tester,
        'phone_${language}_3_hint',
        GameScreen(match: _position(Variant.classic, _middle, 4, 2)),
        hint: true,
      );
      final over = _position(Variant.classic, _middle, 6, 3);
      over.rolls = [
        for (var i = 1; i <= 41; i++)
          RollRecord(i.isEven ? 0 : 1, over.fair.roll(i).$1, over.fair.roll(i).$2),
      ];
      over.finish(0, 1);
      await snap(
        tester,
        'phone_${language}_4_fair_dice',
        Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 28),
              child: FairDiceSheet(match: over),
            ),
          ),
        ),
      );
      store.update(() {
        store
          ..rating = 1486
          ..bestRating = 1512
          ..winStreak = 4
          ..bestStreak = 9
          ..bestDaily = 12
          ..records = {
            'classic.easy': [21, 6],
            'classic.medium': [17, 14],
            'nardy.easy': [9, 5],
          };
        for (var i = 1; i <= 1400; i++) {
          final (a, b) = over.fair.roll(i);
          (i.isEven ? store.myDice : store.theirDice).add(a, b);
        }
      });
      await snap(tester, 'phone_${language}_5_statistics', const StatsScreen());
    });
  }

  testWidgets('feature graphic', (tester) async {
    const size = Size(1024, 500);
    await show(
      tester,
      size,
      Scaffold(
        body: Stack(
          children: [
            Positioned(
              right: -150,
              top: -120,
              width: 900,
              height: 780,
              child: Transform.rotate(
                angle: -0.1,
                child: BoardPicture(
                  theme: BoardTheme.byId('walnut'),
                  sides: [
                    for (final side in _middle) [for (var p = 0; p < 26; p++) side[p] ?? 0],
                  ],
                  dice: const (6, 5),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  stops: [0.26, 0.62],
                  colors: [Tone.night, Color(0x0017110E)],
                ),
              ),
              child: SizedBox.expand(),
            ),
            const Positioned(
              left: 56,
              top: 0,
              bottom: 0,
              child: Center(
                child: Text(
                  'Backgammon\n& Long Nardy',
                  style: TextStyle(
                    fontFamily: 'Alegreya',
                    fontWeight: FontWeight.w700,
                    fontSize: 68,
                    height: 1.08,
                    color: Tone.ivory,
                    shadows: [Shadow(blurRadius: 18)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await shot(tester, 'feature', scale: 1);
  });
}
