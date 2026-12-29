import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/ai.dart';
import '../engine/board.dart';
import '../game/game_controller.dart';
import '../game/match_state.dart';

enum Speed {
  slow(1.5),
  normal(1),
  fast(0.55);

  const Speed(this.pace);
  final double pace;
}

/// Counts of each die face and doubles, for the fairness screen.
class DiceTally {
  DiceTally([List<int>? raw]) : raw = raw ?? List.filled(8, 0);

  /// Faces 1-6, then rolls, then doubles.
  final List<int> raw;

  int face(int n) => raw[n - 1];
  int get rolls => raw[6];
  int get doubles => raw[7];

  void add(int a, int b) {
    raw[a - 1]++;
    raw[b - 1]++;
    raw[6]++;
    if (a == b) raw[7]++;
  }
}

/// All on-device state: settings, progress, statistics and the saved game.
class Store extends ChangeNotifier {
  Store(this._p) {
    _load();
  }

  static Future<Store> open() async => Store(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    ),
  );

  static const freeHintsPerDay = 3;

  final SharedPreferencesWithCache _p;

  // Settings
  late String? language;
  late bool sound, haptics, oneTap, autoRoll, autoForced, autoConfirm;
  late bool showPips;
  late Speed speed;
  late String boardId;

  // Last choices on the new-game screen
  late Variant lastVariant;
  late AiLevel lastLevel;
  late int lastTarget;

  // Progress
  late bool premium;
  late int rating, bestRating;
  late int winStreak, bestStreak;
  late Map<String, List<int>> records; // "variant.level" -> [won, lost]
  late DiceTally myDice, theirDice;
  late int gamesFinished;
  late bool reviewAsked;

  /// Lifetime wins; survives a statistics reset so boards stay unlocked.
  late int unlockWins;
  late int dailyStreak, bestDaily;
  late String lastDaily;
  late bool lastDailyWon;
  late int _hintsUsed, _bonusHints;
  late String _hintDay;

  void _load() {
    language = _p.getString('language');
    sound = _p.getBool('sound') ?? true;
    haptics = _p.getBool('haptics') ?? true;
    oneTap = _p.getBool('oneTap') ?? true;
    autoRoll = _p.getBool('autoRoll') ?? false;
    autoForced = _p.getBool('autoForced') ?? true;
    autoConfirm = _p.getBool('autoConfirm') ?? false;
    showPips = _p.getBool('showPips') ?? true;
    speed = _enum(Speed.values, 'speed', Speed.normal);
    boardId = _p.getString('board') ?? 'walnut';
    lastVariant = _enum(Variant.values, 'variant', Variant.classic);
    lastLevel = _enum(AiLevel.values, 'level', AiLevel.easy);
    lastTarget = _p.getInt('target') ?? 1;
    premium = _p.getBool('premium') ?? false;
    rating = _p.getInt('rating') ?? 1000;
    bestRating = _p.getInt('bestRating') ?? rating;
    winStreak = _p.getInt('winStreak') ?? 0;
    bestStreak = _p.getInt('bestStreak') ?? 0;
    records = {
      for (final e in _json('records').entries)
        e.key: (e.value as List).cast<int>().toList(),
    };
    final dice = _json('dice');
    myDice = DiceTally((dice['me'] as List?)?.cast<int>().toList());
    theirDice = DiceTally((dice['ai'] as List?)?.cast<int>().toList());
    gamesFinished = _p.getInt('games') ?? 0;
    reviewAsked = _p.getBool('reviewAsked') ?? false;
    unlockWins = _p.getInt('unlockWins') ?? 0;
    dailyStreak = _p.getInt('dailyStreak') ?? 0;
    bestDaily = _p.getInt('bestDaily') ?? 0;
    lastDaily = _p.getString('lastDaily') ?? '';
    lastDailyWon = _p.getBool('lastDailyWon') ?? false;
    _hintDay = _p.getString('hintDay') ?? '';
    _hintsUsed = _p.getInt('hintsUsed') ?? 0;
    _bonusHints = _p.getInt('bonusHints') ?? 0;
  }

  T _enum<T extends Enum>(List<T> values, String key, T fallback) =>
      values.asNameMap()[_p.getString(key)] ?? fallback;

  Map<String, dynamic> _json(String key) {
    final text = _p.getString(key);
    return text == null ? {} : jsonDecode(text) as Map<String, dynamic>;
  }

  /// Applies [change] to the fields above, then persists all of them.
  void update(VoidCallback change) {
    change();
    language == null
        ? _p.remove('language')
        : _p.setString('language', language!);
    _p.setBool('sound', sound);
    _p.setBool('haptics', haptics);
    _p.setBool('oneTap', oneTap);
    _p.setBool('autoRoll', autoRoll);
    _p.setBool('autoForced', autoForced);
    _p.setBool('autoConfirm', autoConfirm);
    _p.setBool('showPips', showPips);
    _p.setString('speed', speed.name);
    _p.setString('board', boardId);
    _p.setString('variant', lastVariant.name);
    _p.setString('level', lastLevel.name);
    _p.setInt('target', lastTarget);
    _p.setBool('premium', premium);
    _p.setInt('rating', rating);
    _p.setInt('bestRating', bestRating);
    _p.setInt('winStreak', winStreak);
    _p.setInt('bestStreak', bestStreak);
    _p.setString('records', jsonEncode(records));
    _p.setString(
      'dice',
      jsonEncode({'me': myDice.raw, 'ai': theirDice.raw}),
    );
    _p.setInt('games', gamesFinished);
    _p.setBool('reviewAsked', reviewAsked);
    _p.setInt('unlockWins', unlockWins);
    _p.setInt('dailyStreak', dailyStreak);
    _p.setInt('bestDaily', bestDaily);
    _p.setString('lastDaily', lastDaily);
    _p.setBool('lastDailyWon', lastDailyWon);
    _p.setString('hintDay', _hintDay);
    _p.setInt('hintsUsed', _hintsUsed);
    _p.setInt('bonusHints', _bonusHints);
    notifyListeners();
  }

  PlayPrefs get playPrefs => PlayPrefs(
    autoRoll: autoRoll,
    autoForced: autoForced,
    autoConfirm: autoConfirm,
    pace: speed.pace,
  );

  // Saved game ---------------------------------------------------------------

  void saveMatch(MatchState s) =>
      _p.setString('match', jsonEncode(s.toJson()));

  void clearMatch() {
    _p.remove('match');
    notifyListeners();
  }

  MatchState? loadMatch() {
    try {
      final j = _json('match');
      if (j.isEmpty) return null;
      final s = MatchState.fromJson(j);
      return s.phase == Phase.gameOver && s.matchOver ? null : s;
    } catch (_) {
      return null; // Written by an incompatible version: start afresh.
    }
  }

  // Hints --------------------------------------------------------------------

  static String dayKey(DateTime d) =>
      '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

  int hintsLeft([DateTime? now]) {
    final used = _hintDay == dayKey(now ?? DateTime.now()) ? _hintsUsed : 0;
    return math.max(0, freeHintsPerDay - used) + _bonusHints;
  }

  bool get hasHint => premium || hintsLeft() > 0;

  void spendHint([DateTime? now]) {
    if (premium) return;
    update(() {
      final today = dayKey(now ?? DateTime.now());
      if (_hintDay != today) {
        _hintDay = today;
        _hintsUsed = 0;
      }
      if (_hintsUsed < freeHintsPerDay) {
        _hintsUsed++;
      } else if (_bonusHints > 0) {
        _bonusHints--;
      }
    });
  }

  void addBonusHints(int n) => update(() => _bonusHints += n);

  // Results ------------------------------------------------------------------

  int get totalWins => records.values.fold(0, (a, r) => a + r[0]);
  int get totalLosses => records.values.fold(0, (a, r) => a + r[1]);

  bool dailyDone([DateTime? now]) =>
      lastDaily == dayKey(now ?? DateTime.now());

  /// The streak as it stands today: it lapses after a missed day.
  int currentDailyStreak([DateTime? now]) {
    final today = now ?? DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    return lastDaily == dayKey(today) || lastDaily == dayKey(yesterday)
        ? dailyStreak
        : 0;
  }

  /// Records a finished game, and the match if that ended too. Returns the
  /// rating change (0 unless a match against the computer was decided).
  int recordGame(MatchState s, {DateTime? now}) {
    var change = 0;
    update(() {
      gamesFinished++;
      if (s.mode == GameMode.twoPlayers) return;
      for (final r in s.rolls) {
        if (r.player == 0) myDice.add(r.d1, r.d2);
        if (r.player == 1) theirDice.add(r.d1, r.d2);
      }
      if (!s.matchOver) return;
      final won = s.score[0] > s.score[1];
      final key = '${s.variant.name}.${s.level.name}';
      (records[key] ??= [0, 0])[won ? 0 : 1]++;
      if (won) unlockWins++;
      winStreak = won ? winStreak + 1 : 0;
      bestStreak = math.max(bestStreak, winStreak);
      // Longer matches are less of a lottery, so they count for more.
      final weight = 24 * math.sqrt(s.target);
      final scale = 400 / math.sqrt(s.target);
      final expected =
          1 / (1 + math.pow(10, (s.level.rating - rating) / scale));
      change = (weight * ((won ? 1 : 0) - expected)).round();
      rating = math.max(100, rating + change);
      bestRating = math.max(bestRating, rating);
      if (s.mode == GameMode.daily) {
        final today = now ?? DateTime.now();
        if (!dailyDone(today)) {
          dailyStreak = currentDailyStreak(today) + 1;
          bestDaily = math.max(bestDaily, dailyStreak);
          lastDaily = dayKey(today);
          lastDailyWon = won;
        }
      }
    });
    return change;
  }

  void resetStats() => update(() {
    rating = bestRating = 1000;
    winStreak = bestStreak = 0;
    records = {};
    myDice = DiceTally();
    theirDice = DiceTally();
  });
}
