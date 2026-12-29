// Every screen outside the game, in every language on a small phone, where
// text is most likely to overflow. See screens_test.dart for SHOTS.
import 'package:backgammon/engine/ai.dart';
import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/fair_dice.dart';
import 'package:backgammon/game/match_state.dart';
import 'package:backgammon/ui/boards_screen.dart';
import 'package:backgammon/ui/fair_dice_sheet.dart';
import 'package:backgammon/ui/hints_sheet.dart';
import 'package:backgammon/ui/home_screen.dart';
import 'package:backgammon/ui/new_game_sheet.dart';
import 'package:backgammon/ui/premium_screen.dart';
import 'package:backgammon/ui/rules_screen.dart';
import 'package:backgammon/ui/settings_screen.dart';
import 'package:backgammon/ui/stats_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

MatchState finished() => MatchState(
  variant: Variant.classic,
  mode: GameMode.computer,
  level: AiLevel.hard,
  target: 1,
  dice: FairDice('pages'),
)
  ..rolls = [
    for (var i = 1; i < 60; i++)
      RollRecord(i.isEven ? 0 : 1, FairDice('pages').roll(i).$1, FairDice('pages').roll(i).$2),
  ]
  ..finish(0, 1);

void main() {
  setUpAll(loadFonts);
  setUp(resetApp);

  final pages = <String, Widget Function()>{
    'home': () => const HomeScreen(),
    'new_game': () => const Scaffold(body: NewGameSheet(mode: GameMode.computer)),
    'boards': () => const BoardsScreen(),
    'stats': () => const StatsScreen(),
    'rules': () => const RulesScreen(initial: Variant.nardy),
    'settings': () => const SettingsScreen(),
    'premium': () => const PremiumScreen(),
    'hints': () => const Scaffold(body: HintsSheet()),
    'fair_dice': () => Scaffold(body: FairDiceSheet(match: finished())),
  };

  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets(name, (tester) async {
      store.recordGame(finished());
      for (final language in const ['en', 'ru', 'hy', 'tr']) {
        store.update(() => store.language = language);
        await show(tester, sizes['small']!, page());
        if (language == 'en' || language == 'hy') await shot(tester, '${name}_$language');
        expect(tester.takeException(), isNull, reason: '$name in $language');
        expect(brokenWords(tester), isEmpty, reason: '$name in $language');
      }
      store.update(() => store.language = 'en');
      await show(tester, sizes['wide']!, page());
      expect(tester.takeException(), isNull, reason: '$name in landscape');
      if (name == 'new_game') expect(find.text('Start game').hitTestable(), findsOneWidget);
    });
  }
}
