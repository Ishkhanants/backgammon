import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'l10n_en.dart';
import 'l10n_hy.dart';
import 'l10n_ru.dart';
import 'l10n_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hy'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get appTitle;

  /// No description provided for @playComputer.
  ///
  /// In en, this message translates to:
  /// **'Play the computer'**
  String get playComputer;

  /// No description provided for @twoPlayers.
  ///
  /// In en, this message translates to:
  /// **'Two players'**
  String get twoPlayers;

  /// No description provided for @dailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get dailyChallenge;

  /// No description provided for @dailyBody.
  ///
  /// In en, this message translates to:
  /// **'One game a day. Everyone gets the same dice.'**
  String get dailyBody;

  /// No description provided for @dailyDone.
  ///
  /// In en, this message translates to:
  /// **'Played today. New dice tomorrow.'**
  String get dailyDone;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day in a row} other{{n} days in a row}}'**
  String streakDays(int n);

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue game'**
  String get continueGame;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @classic.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get classic;

  /// No description provided for @nardy.
  ///
  /// In en, this message translates to:
  /// **'Long Nardy'**
  String get nardy;

  /// No description provided for @classicHint.
  ///
  /// In en, this message translates to:
  /// **'Hit, block and race home. Matches use the doubling cube.'**
  String get classicHint;

  /// No description provided for @nardyHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone moves the same way. No hitting, one checker off the head per turn.'**
  String get nardyHint;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get levelEasy;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get levelHard;

  /// No description provided for @levelExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get levelExpert;

  /// No description provided for @game.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get game;

  /// No description provided for @opponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get opponent;

  /// No description provided for @matchLength.
  ///
  /// In en, this message translates to:
  /// **'Match length'**
  String get matchLength;

  /// No description provided for @matchPoints.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} point} other{{n} points}}'**
  String matchPoints(int n);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get start;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @computer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computer;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @roll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get roll;

  /// No description provided for @doubleIt.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get doubleIt;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @autoFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish for me'**
  String get autoFinish;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get thinking;

  /// No description provided for @noMoves.
  ///
  /// In en, this message translates to:
  /// **'{name}: no legal move'**
  String noMoves(String name);

  /// No description provided for @startsFirst.
  ///
  /// In en, this message translates to:
  /// **'{name}: first move'**
  String startsFirst(String name);

  /// No description provided for @doubleOffer.
  ///
  /// In en, this message translates to:
  /// **'{name}: double to {n}?'**
  String doubleOffer(String name, int n);

  /// No description provided for @doubleOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Take to play on for double points, or drop and lose {n, plural, one{{n} point} other{{n} points}}.'**
  String doubleOfferBody(int n);

  /// No description provided for @take.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get take;

  /// No description provided for @drop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get drop;

  /// No description provided for @doubleTaken.
  ///
  /// In en, this message translates to:
  /// **'Double taken'**
  String get doubleTaken;

  /// No description provided for @youWin.
  ///
  /// In en, this message translates to:
  /// **'You win'**
  String get youWin;

  /// No description provided for @youLose.
  ///
  /// In en, this message translates to:
  /// **'Computer wins'**
  String get youLose;

  /// No description provided for @sideWins.
  ///
  /// In en, this message translates to:
  /// **'{name} wins'**
  String sideWins(String name);

  /// No description provided for @winGammon.
  ///
  /// In en, this message translates to:
  /// **'Gammon'**
  String get winGammon;

  /// No description provided for @winBackgammon.
  ///
  /// In en, this message translates to:
  /// **'Backgammon'**
  String get winBackgammon;

  /// No description provided for @winMars.
  ///
  /// In en, this message translates to:
  /// **'Mars'**
  String get winMars;

  /// No description provided for @nextGame.
  ///
  /// In en, this message translates to:
  /// **'Next game'**
  String get nextGame;

  /// No description provided for @rematch.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get rematch;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Move accuracy'**
  String get accuracy;

  /// No description provided for @diceLuck.
  ///
  /// In en, this message translates to:
  /// **'Dice luck'**
  String get diceLuck;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @resign.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get resign;

  /// No description provided for @resignBody.
  ///
  /// In en, this message translates to:
  /// **'You will lose this game.'**
  String get resignBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @crawford.
  ///
  /// In en, this message translates to:
  /// **'Crawford game: no doubling'**
  String get crawford;

  /// No description provided for @matchTo.
  ///
  /// In en, this message translates to:
  /// **'Match to {n}'**
  String matchTo(int n);

  /// No description provided for @pips.
  ///
  /// In en, this message translates to:
  /// **'Pips {n}'**
  String pips(int n);

  /// No description provided for @boards.
  ///
  /// In en, this message translates to:
  /// **'Boards'**
  String get boards;

  /// No description provided for @boardWalnut.
  ///
  /// In en, this message translates to:
  /// **'Walnut'**
  String get boardWalnut;

  /// No description provided for @boardEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get boardEmerald;

  /// No description provided for @boardCarpet.
  ///
  /// In en, this message translates to:
  /// **'Carpet'**
  String get boardCarpet;

  /// No description provided for @boardTuff.
  ///
  /// In en, this message translates to:
  /// **'Tuff stone'**
  String get boardTuff;

  /// No description provided for @boardMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get boardMidnight;

  /// No description provided for @unlockWins.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Unlocks after {n} more win} other{Unlocks after {n} more wins}}'**
  String unlockWins(int n);

  /// No description provided for @inUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get inUse;

  /// No description provided for @useBoard.
  ///
  /// In en, this message translates to:
  /// **'Use this board'**
  String get useBoard;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Play without limits'**
  String get premiumTitle;

  /// No description provided for @premiumNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get premiumNoAds;

  /// No description provided for @premiumBoards.
  ///
  /// In en, this message translates to:
  /// **'Every board, straight away'**
  String get premiumBoards;

  /// No description provided for @premiumHints.
  ///
  /// In en, this message translates to:
  /// **'Unlimited hints'**
  String get premiumHints;

  /// No description provided for @premiumOnce.
  ///
  /// In en, this message translates to:
  /// **'Pay once. No subscription.'**
  String get premiumOnce;

  /// No description provided for @buyFor.
  ///
  /// In en, this message translates to:
  /// **'Get Premium for {price}'**
  String buyFor(String price);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get restore;

  /// No description provided for @nothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No earlier purchase found on this Google account.'**
  String get nothingToRestore;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play is not available right now. Check your connection and try again.'**
  String get storeUnavailable;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active. Thank you!'**
  String get premiumActive;

  /// No description provided for @hintsGone.
  ///
  /// In en, this message translates to:
  /// **'No hints left today'**
  String get hintsGone;

  /// No description provided for @hintsGoneBody.
  ///
  /// In en, this message translates to:
  /// **'You get 3 new hints tomorrow.'**
  String get hintsGoneBody;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad for 3 hints'**
  String get watchAd;

  /// No description provided for @adUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No ad is available right now. Try again in a minute.'**
  String get adUnavailable;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @bestRating.
  ///
  /// In en, this message translates to:
  /// **'Best rating'**
  String get bestRating;

  /// No description provided for @winStreak.
  ///
  /// In en, this message translates to:
  /// **'Win streak'**
  String get winStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// No description provided for @bestDaily.
  ///
  /// In en, this message translates to:
  /// **'Best daily streak'**
  String get bestDaily;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'Matches against the computer'**
  String get matches;

  /// No description provided for @wonOf.
  ///
  /// In en, this message translates to:
  /// **'{won} won, {lost} lost'**
  String wonOf(int won, int lost);

  /// No description provided for @diceChart.
  ///
  /// In en, this message translates to:
  /// **'How often each number came up'**
  String get diceChart;

  /// No description provided for @diceExpected.
  ///
  /// In en, this message translates to:
  /// **'The line marks 16.7%, the share fair dice settle at over time.'**
  String get diceExpected;

  /// No description provided for @diceRolls.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} roll} other{{n} rolls}}'**
  String diceRolls(int n);

  /// No description provided for @diceDoubles.
  ///
  /// In en, this message translates to:
  /// **'{share} doubles'**
  String diceDoubles(String share);

  /// No description provided for @noStats.
  ///
  /// In en, this message translates to:
  /// **'Finish a game against the computer to see your statistics.'**
  String get noStats;

  /// No description provided for @resetStats.
  ///
  /// In en, this message translates to:
  /// **'Reset statistics'**
  String get resetStats;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Rating, results and dice counts will be erased. Boards you have unlocked stay unlocked.'**
  String get resetBody;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @fairDice.
  ///
  /// In en, this message translates to:
  /// **'Fair dice'**
  String get fairDice;

  /// No description provided for @fairIntro.
  ///
  /// In en, this message translates to:
  /// **'Every roll of this game was fixed before the first move. The computer sees only the dice already on the table.'**
  String get fairIntro;

  /// No description provided for @fairCommit.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint (SHA-256 of the key)'**
  String get fairCommit;

  /// No description provided for @fairKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get fairKey;

  /// No description provided for @fairKeyHidden.
  ///
  /// In en, this message translates to:
  /// **'Shown when the game ends'**
  String get fairKeyHidden;

  /// No description provided for @fairHow.
  ///
  /// In en, this message translates to:
  /// **'To check: the SHA-256 of the key must equal the fingerprint. Roll n comes from the SHA-256 of \"key:n\": take the first two bytes below 252, divide each by 6 and add 1 to the remainder.'**
  String get fairHow;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @checkDice.
  ///
  /// In en, this message translates to:
  /// **'Check the dice'**
  String get checkDice;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get systemLanguage;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get haptics;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Game speed'**
  String get speed;

  /// No description provided for @speedSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get speedSlow;

  /// No description provided for @speedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get speedNormal;

  /// No description provided for @speedFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get speedFast;

  /// No description provided for @oneTap.
  ///
  /// In en, this message translates to:
  /// **'One-tap moves'**
  String get oneTap;

  /// No description provided for @oneTapBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a checker to play the first die. Tap the dice to swap them. Dragging always works.'**
  String get oneTapBody;

  /// No description provided for @autoRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll automatically'**
  String get autoRoll;

  /// No description provided for @autoForced.
  ///
  /// In en, this message translates to:
  /// **'Play forced moves automatically'**
  String get autoForced;

  /// No description provided for @autoConfirm.
  ///
  /// In en, this message translates to:
  /// **'End turn automatically'**
  String get autoConfirm;

  /// No description provided for @showPips.
  ///
  /// In en, this message translates to:
  /// **'Show pip count'**
  String get showPips;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacy;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @fontLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get fontLicences;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @rulesGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get rulesGoalTitle;

  /// No description provided for @rulesClassicGoal.
  ///
  /// In en, this message translates to:
  /// **'Bring all 15 checkers into your home, the bottom right quarter, then bear them off. First to finish wins.'**
  String get rulesClassicGoal;

  /// No description provided for @rulesMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get rulesMoveTitle;

  /// No description provided for @rulesClassicMove.
  ///
  /// In en, this message translates to:
  /// **'Each die moves one checker. A double is played four times. You may land anywhere except on two or more enemy checkers. Use both dice if you can; if only one fits, it must be the larger.'**
  String get rulesClassicMove;

  /// No description provided for @rulesHitTitle.
  ///
  /// In en, this message translates to:
  /// **'Hitting'**
  String get rulesHitTitle;

  /// No description provided for @rulesClassicHit.
  ///
  /// In en, this message translates to:
  /// **'Landing on a single enemy checker sends it to the bar. It must re-enter in your home before its owner can move anything else.'**
  String get rulesClassicHit;

  /// No description provided for @rulesOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Bearing off'**
  String get rulesOffTitle;

  /// No description provided for @rulesOff.
  ///
  /// In en, this message translates to:
  /// **'With all your checkers home, a die takes off a checker from that point. If the point and everything behind it is empty, take one from the highest point you hold.'**
  String get rulesOff;

  /// No description provided for @rulesScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Scoring'**
  String get rulesScoreTitle;

  /// No description provided for @rulesClassicScore.
  ///
  /// In en, this message translates to:
  /// **'A win is 1 point. It is 2 (gammon) if the loser has borne off nothing, and 3 (backgammon) if they also have a checker on the bar or in your home. Before rolling you may offer to double the stakes.'**
  String get rulesClassicScore;

  /// No description provided for @rulesNardyGoal.
  ///
  /// In en, this message translates to:
  /// **'All 15 checkers start on one point, the head. Take them once around the board into your home and bear them off first.'**
  String get rulesNardyGoal;

  /// No description provided for @rulesNardyMove.
  ///
  /// In en, this message translates to:
  /// **'Both sides move anticlockwise. Only one checker may leave the head each turn; two on your very first turn if you roll 3-3, 4-4 or 6-6.'**
  String get rulesNardyMove;

  /// No description provided for @rulesBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocking'**
  String get rulesBlockTitle;

  /// No description provided for @rulesNardyBlock.
  ///
  /// In en, this message translates to:
  /// **'There is no hitting: one checker is enough to hold a point. You may not build a wall of six points in a row unless at least one enemy checker is already past it.'**
  String get rulesNardyBlock;

  /// No description provided for @rulesNardyScore.
  ///
  /// In en, this message translates to:
  /// **'A win is 1 point, or 2 (mars) if the loser has borne off nothing. There is no doubling cube.'**
  String get rulesNardyScore;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hy', 'ru', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LEn();
    case 'hy':
      return LHy();
    case 'ru':
      return LRu();
    case 'tr':
      return LTr();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
