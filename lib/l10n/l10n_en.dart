// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Backgammon';

  @override
  String get playComputer => 'Play the computer';

  @override
  String get twoPlayers => 'Two players';

  @override
  String get dailyChallenge => 'Daily challenge';

  @override
  String get dailyBody => 'One game a day. Everyone gets the same dice.';

  @override
  String get dailyDone => 'Played today. New dice tomorrow.';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '$n day in a row',
    );
    return '$_temp0';
  }

  @override
  String get continueGame => 'Continue game';

  @override
  String get newGame => 'New game';

  @override
  String get classic => 'Backgammon';

  @override
  String get nardy => 'Long Nardy';

  @override
  String get classicHint =>
      'Hit, block and race home. Matches use the doubling cube.';

  @override
  String get nardyHint =>
      'Everyone moves the same way. No hitting, one checker off the head per turn.';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelEasy => 'Easy';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHard => 'Hard';

  @override
  String get levelExpert => 'Expert';

  @override
  String get game => 'Game';

  @override
  String get opponent => 'Opponent';

  @override
  String get matchLength => 'Match length';

  @override
  String matchPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return '$_temp0';
  }

  @override
  String get start => 'Start game';

  @override
  String get you => 'You';

  @override
  String get computer => 'Computer';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get roll => 'Roll';

  @override
  String get doubleIt => 'Double';

  @override
  String get undo => 'Undo';

  @override
  String get done => 'Done';

  @override
  String get hint => 'Hint';

  @override
  String get autoFinish => 'Finish for me';

  @override
  String get thinking => 'Thinking';

  @override
  String noMoves(String name) {
    return '$name: no legal move';
  }

  @override
  String startsFirst(String name) {
    return '$name: first move';
  }

  @override
  String doubleOffer(String name, int n) {
    return '$name: double to $n?';
  }

  @override
  String doubleOfferBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return 'Take to play on for double points, or drop and lose $_temp0.';
  }

  @override
  String get take => 'Take';

  @override
  String get drop => 'Drop';

  @override
  String get doubleTaken => 'Double taken';

  @override
  String get youWin => 'You win';

  @override
  String get youLose => 'Computer wins';

  @override
  String sideWins(String name) {
    return '$name wins';
  }

  @override
  String get winGammon => 'Gammon';

  @override
  String get winBackgammon => 'Backgammon';

  @override
  String get winMars => 'Mars';

  @override
  String get nextGame => 'Next game';

  @override
  String get rematch => 'Play again';

  @override
  String get home => 'Home';

  @override
  String get accuracy => 'Move accuracy';

  @override
  String get diceLuck => 'Dice luck';

  @override
  String get rating => 'Rating';

  @override
  String get resign => 'Resign';

  @override
  String get resignBody => 'You will lose this game.';

  @override
  String get cancel => 'Cancel';

  @override
  String get crawford => 'Crawford game: no doubling';

  @override
  String matchTo(int n) {
    return 'Match to $n';
  }

  @override
  String pips(int n) {
    return 'Pips $n';
  }

  @override
  String get boards => 'Boards';

  @override
  String get boardWalnut => 'Walnut';

  @override
  String get boardEmerald => 'Emerald';

  @override
  String get boardCarpet => 'Carpet';

  @override
  String get boardTuff => 'Tuff stone';

  @override
  String get boardMidnight => 'Midnight';

  @override
  String unlockWins(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Unlocks after $n more wins',
      one: 'Unlocks after $n more win',
    );
    return '$_temp0';
  }

  @override
  String get inUse => 'In use';

  @override
  String get useBoard => 'Use this board';

  @override
  String get premium => 'Premium';

  @override
  String get premiumTitle => 'Play without limits';

  @override
  String get premiumNoAds => 'No ads, ever';

  @override
  String get premiumBoards => 'Every board, straight away';

  @override
  String get premiumHints => 'Unlimited hints';

  @override
  String get premiumOnce => 'Pay once. No subscription.';

  @override
  String buyFor(String price) {
    return 'Get Premium for $price';
  }

  @override
  String get restore => 'Restore purchase';

  @override
  String get nothingToRestore =>
      'No earlier purchase found on this Google account.';

  @override
  String get storeUnavailable =>
      'Google Play is not available right now. Check your connection and try again.';

  @override
  String get premiumActive => 'Premium is active. Thank you!';

  @override
  String get hintsGone => 'No hints left today';

  @override
  String get hintsGoneBody => 'You get 3 new hints tomorrow.';

  @override
  String get watchAd => 'Watch an ad for 3 hints';

  @override
  String get adUnavailable =>
      'No ad is available right now. Try again in a minute.';

  @override
  String get statistics => 'Statistics';

  @override
  String get bestRating => 'Best rating';

  @override
  String get winStreak => 'Win streak';

  @override
  String get bestStreak => 'Best streak';

  @override
  String get bestDaily => 'Best daily streak';

  @override
  String get matches => 'Matches against the computer';

  @override
  String wonOf(int won, int lost) {
    return '$won won, $lost lost';
  }

  @override
  String get diceChart => 'How often each number came up';

  @override
  String get diceExpected =>
      'The line marks 16.7%, the share fair dice settle at over time.';

  @override
  String diceRolls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rolls',
      one: '$n roll',
    );
    return '$_temp0';
  }

  @override
  String diceDoubles(String share) {
    return '$share doubles';
  }

  @override
  String get noStats =>
      'Finish a game against the computer to see your statistics.';

  @override
  String get resetStats => 'Reset statistics';

  @override
  String get resetBody =>
      'Rating, results and dice counts will be erased. Boards you have unlocked stay unlocked.';

  @override
  String get reset => 'Reset';

  @override
  String get fairDice => 'Fair dice';

  @override
  String get fairIntro =>
      'Every roll of this game was fixed before the first move. The computer sees only the dice already on the table.';

  @override
  String get fairCommit => 'Fingerprint (SHA-256 of the key)';

  @override
  String get fairKey => 'Key';

  @override
  String get fairKeyHidden => 'Shown when the game ends';

  @override
  String get fairHow =>
      'To check: the SHA-256 of the key must equal the fingerprint. Roll n comes from the SHA-256 of \"key:n\": take the first two bytes below 252, divide each by 6 and add 1 to the remainder.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get checkDice => 'Check the dice';

  @override
  String get howToPlay => 'How to play';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Same as phone';

  @override
  String get sound => 'Sound';

  @override
  String get haptics => 'Vibration';

  @override
  String get speed => 'Game speed';

  @override
  String get speedSlow => 'Slow';

  @override
  String get speedNormal => 'Normal';

  @override
  String get speedFast => 'Fast';

  @override
  String get oneTap => 'One-tap moves';

  @override
  String get oneTapBody =>
      'Tap a checker to play the first die. Tap the dice to swap them. Dragging always works.';

  @override
  String get autoRoll => 'Roll automatically';

  @override
  String get autoForced => 'Play forced moves automatically';

  @override
  String get autoConfirm => 'End turn automatically';

  @override
  String get showPips => 'Show pip count';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get fontLicences => 'Licences';

  @override
  String get menu => 'Menu';

  @override
  String get close => 'Close';

  @override
  String get rulesGoalTitle => 'Goal';

  @override
  String get rulesClassicGoal =>
      'Bring all 15 checkers into your home, the bottom right quarter, then bear them off. First to finish wins.';

  @override
  String get rulesMoveTitle => 'Moving';

  @override
  String get rulesClassicMove =>
      'Each die moves one checker. A double is played four times. You may land anywhere except on two or more enemy checkers. Use both dice if you can; if only one fits, it must be the larger.';

  @override
  String get rulesHitTitle => 'Hitting';

  @override
  String get rulesClassicHit =>
      'Landing on a single enemy checker sends it to the bar. It must re-enter in your home before its owner can move anything else.';

  @override
  String get rulesOffTitle => 'Bearing off';

  @override
  String get rulesOff =>
      'With all your checkers home, a die takes off a checker from that point. If the point and everything behind it is empty, take one from the highest point you hold.';

  @override
  String get rulesScoreTitle => 'Scoring';

  @override
  String get rulesClassicScore =>
      'A win is 1 point. It is 2 (gammon) if the loser has borne off nothing, and 3 (backgammon) if they also have a checker on the bar or in your home. Before rolling you may offer to double the stakes.';

  @override
  String get rulesNardyGoal =>
      'All 15 checkers start on one point, the head. Take them once around the board into your home and bear them off first.';

  @override
  String get rulesNardyMove =>
      'Both sides move anticlockwise. Only one checker may leave the head each turn; two on your very first turn if you roll 3-3, 4-4 or 6-6.';

  @override
  String get rulesBlockTitle => 'Blocking';

  @override
  String get rulesNardyBlock =>
      'There is no hitting: one checker is enough to hold a point. You may not build a wall of six points in a row unless at least one enemy checker is already past it.';

  @override
  String get rulesNardyScore =>
      'A win is 1 point, or 2 (mars) if the loser has borne off nothing. There is no doubling cube.';
}
