import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/board.dart';
import '../game/game_controller.dart';
import '../game/match_state.dart';
import '../l10n/l10n.dart';
import '../services/review.dart';
import '../services/services.dart';
import '../services/store.dart';
import 'board/board_theme.dart';
import 'board/board_view.dart';
import 'fair_dice_sheet.dart';
import 'hints_sheet.dart';
import 'look.dart';
import 'names.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.match});

  final MatchState match;

  static Future<void> open(BuildContext context, MatchState match) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => GameScreen(match: match)),
      );

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final Services _app = Services.of(context);
  late GameController _c;
  bool _started = false;
  bool _reviewed = false;
  bool _leavingScore = false;
  int? _ratingChange;

  MatchState get s => _c.s;
  Store get _store => _app.store;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _open(widget.match);
  }

  void _open(MatchState match) {
    _reviewed = match.phase == Phase.gameOver;
    _ratingChange = null;
    _c = GameController(
      match,
      ai: _app.ai,
      prefs: () => _store.playPrefs,
      onSave: _store.saveMatch,
      onSfx: _app.sound.play,
      onGameOver: _finished,
    );
    // Let the route finish opening before the dice start rolling.
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _c.begin();
    });
  }

  void _finished(MatchState m) {
    final change = _store.recordGame(m);
    if (m.matchOver) _store.clearMatch();
    setState(() {
      _reviewed = true;
      _ratingChange = change == 0 ? null : change;
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Leaves the score screen, the one place where an ad or a request for a
  /// rating interrupts nothing.
  Future<void> _afterScore(VoidCallback go) async {
    if (_leavingScore) return;
    _leavingScore = true;
    final won = s.matchOver && s.winner == 0 && s.mode != GameMode.twoPlayers;
    if (!won || !await askForReview(_store)) await _app.ads.betweenGames();
    _leavingScore = false;
    if (mounted) go();
  }

  void _next() {
    if (s.matchOver) {
      final old = _c;
      setState(
        () => _open(
          MatchState(
            variant: old.s.variant,
            mode: old.s.mode == GameMode.daily ? GameMode.computer : old.s.mode,
            level: old.s.level,
            target: old.s.target,
          ),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    } else {
      setState(() {
        _reviewed = false;
        _ratingChange = null;
      });
      _c.nextGame();
    }
  }

  Future<void> _hint() async {
    if (!_store.hasHint && !await HintsSheet.show(context)) return;
    if (mounted && await _c.requestHint()) _store.spendHint();
  }

  Future<void> _resign() async {
    final l = L.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.resign),
        content: Text(l.resignBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.resign, style: const TextStyle(color: Tone.saffron)),
          ),
        ],
      ),
    );
    if (sure ?? false) _c.resign();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_c, _store]),
          builder: (context, _) => LayoutBuilder(
            builder: (context, box) => Stack(
              fit: StackFit.expand,
              children: [
                box.maxWidth > box.maxHeight ? _wide(box) : _tall(box),
                if (s.phase == Phase.gameOver && _reviewed) _gameOver(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tall(BoxConstraints box) => Column(
    children: [
      _TopBar(title: _title(), onBack: _leave, menu: _menu()),
      _PlayerStrip(state: s, player: 1, showPips: _store.showPips),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: _board(),
        ),
      ),
      _PlayerStrip(state: s, player: 0, showPips: _store.showPips),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: _actions(Axis.horizontal),
      ),
    ],
  );

  Widget _wide(BoxConstraints box) {
    final side = math.max(132.0, box.maxWidth * 0.16);
    return Row(
      children: [
        SizedBox(
          width: side,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: L.of(context).home,
                    onPressed: _leave,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const Spacer(),
                  _menu(),
                ],
              ),
              Expanded(
                child: _PlayerStrip(state: s, player: 1, showPips: _store.showPips, stacked: true),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(_title(), style: const TextStyle(color: Tone.muted, fontSize: 13)),
              ),
              Expanded(
                child: _PlayerStrip(state: s, player: 0, showPips: _store.showPips, stacked: true),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(padding: const EdgeInsets.all(6), child: _board()),
        ),
        SizedBox(
          width: side,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: _actions(Axis.vertical),
          ),
        ),
      ],
    );
  }

  void _push(Widget screen) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => screen),
  );

  void _leave() => Navigator.of(context).maybePop();

  String _title() {
    final l = L.of(context);
    if (s.crawford) return l.crawford;
    if (s.mode == GameMode.daily) return l.dailyChallenge;
    return s.target > 1 ? l.matchTo(s.target) : l.variant(s.variant);
  }

  Widget _menu() {
    final l = L.of(context);
    return PopupMenuButton<VoidCallback>(
      tooltip: l.menu,
      color: Tone.raised,
      icon: const Icon(Icons.more_vert),
      onSelected: (f) => f(),
      itemBuilder: (_) => [
        PopupMenuItem(value: () => FairDiceSheet.show(context, s), child: Text(l.fairDice)),
        PopupMenuItem(
          value: () => _push(RulesScreen(initial: s.variant)),
          child: Text(l.howToPlay),
        ),
        PopupMenuItem(value: () => _push(const SettingsScreen()), child: Text(l.settings)),
        if (s.phase != Phase.opening && s.phase != Phase.gameOver)
          PopupMenuItem(value: _resign, child: Text(l.resign)),
      ],
    );
  }

  Widget _board() => LayoutBuilder(
    builder: (context, box) => Center(
      child: SizedBox.fromSize(
        size: boardSizeFor(box),
        child: Stack(
          fit: StackFit.expand,
          children: [
            BoardView(
              controller: _c,
              theme: BoardTheme.byId(_store.boardId),
              oneTap: _store.oneTap,
              pace: _store.speed.pace,
            ),
            // Over the half of the board where the dice are not.
            IgnorePointer(
              child: Align(
                alignment: Alignment(s.turn == 0 ? -0.95 : 0.72, 0),
                child: FractionallySizedBox(
                  widthFactor: 0.42,
                  child: Center(heightFactor: 1, child: _notice()),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _notice() {
    final l = L.of(context);
    final name = l.player(s, _c.noticePlayer);
    final text = switch (_c.notice) {
      Notice.noMoves => l.noMoves(name),
      Notice.starts => l.startsFirst(name),
      Notice.doubleTaken => l.doubleTaken,
      null => null,
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: text == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(text),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Tone.night.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
    );
  }

  Widget _actions(Axis axis) {
    final l = L.of(context);
    final wide = axis == Axis.vertical;
    if (_c.mustAnswerDouble) {
      return _CubeOffer(
        text: l.doubleOffer(l.player(s, s.turn), s.cube * 2),
        body: l.doubleOfferBody(s.cube),
        onTake: () => _c.answerDouble(true),
        onDrop: () => _c.answerDouble(false),
        stacked: wide,
      );
    }
    final hints = _store.premium ? null : _store.hintsLeft();
    final moving = s.phase == Phase.move && _c.humanTurn;
    final primary = _c.canRoll
        ? FilledButton(onPressed: _c.roll, child: Text(l.roll))
        : FilledButton(
            onPressed: _c.canConfirm ? _c.confirm : null,
            child: Text(l.done),
          );
    final showPrimary = _c.canRoll || moving;
    final left = s.usesCube && _c.canRoll
        ? OutlinedButton(
            onPressed: _c.canDouble ? _c.offerDouble : null,
            child: _fit(l.doubleIt),
          )
        : OutlinedButton(
            onPressed: _c.canUndo ? _c.undo : null,
            child: _fit(l.undo),
          );
    final right = _c.canAutoPlay && _c.humanTurn
        ? OutlinedButton(onPressed: _c.startAutoPlay, child: _fit(l.autoFinish))
        : OutlinedButton(
            onPressed: moving && !_c.hintLoading && s.mode != GameMode.daily
                ? _hint
                : null,
            child: _fit(hints == null ? l.hint : '${l.hint} ($hints)'),
          );
    Widget keep(bool show, Widget w) => Visibility(
      visible: show,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: w,
    );
    if (wide) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          keep(showPrimary, right),
          keep(showPrimary, left),
          keep(showPrimary, primary),
        ],
      );
    }
    return Row(
      spacing: 10,
      children: [
        Expanded(flex: 3, child: keep(showPrimary, left)),
        Expanded(flex: 4, child: keep(showPrimary, primary)),
        Expanded(flex: 3, child: keep(showPrimary, right)),
      ],
    );
  }

  Widget _fit(String text) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));

  Widget _gameOver() {
    final l = L.of(context);
    final text = Theme.of(context).textTheme;
    final against = s.mode != GameMode.twoPlayers;
    final kind = switch (s.pointsWon ~/ s.cube) {
      3 => l.winBackgammon,
      2 => s.variant == Variant.classic ? l.winGammon : l.winMars,
      _ => null,
    };
    final title = against
        ? (s.winner == 0 ? l.youWin : l.youLose)
        : l.sideWins(l.player(s, s.winner));
    return ColoredBox(
      color: const Color(0xA6000000),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Material(
              color: Tone.panel,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: text.displaySmall),
                    const SizedBox(height: 4),
                    Text(
                      [?kind, l.matchPoints(s.pointsWon)].join(', '),
                      style: const TextStyle(color: Tone.muted, fontSize: 16),
                    ),
                    const SizedBox(height: 18),
                    _summary(l, against),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => _afterScore(_next),
                      child: Text(s.matchOver ? l.rematch : l.nextGame),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => _afterScore(_leave),
                            child: Text(l.home),
                          ),
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: () => FairDiceSheet.show(context, s),
                            child: Text(l.checkDice, textAlign: TextAlign.center),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _summary(L l, bool against) {
    String accuracy(int p) => s.decisions[p] == 0
        ? '–'
        : '${(100 * math.exp(-6 * s.errors[p] / s.decisions[p])).round()}%';
    String luck(int p) {
      final v = s.luck[p];
      return '${v < 0 ? '−' : '+'}${v.abs().toStringAsFixed(1)}';
    }

    TableRow row(String label, String a, String b, {bool head = false}) {
      final style = TextStyle(
        fontSize: head ? 14 : 16,
        color: head ? Tone.muted : Tone.ivory,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
      Widget cell(String t, TextAlign align, [Color? color]) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Text(t, textAlign: align, style: style.copyWith(color: color)),
      );
      return TableRow(
        children: [
          cell(label, TextAlign.start, Tone.muted),
          cell(a, TextAlign.end),
          cell(b, TextAlign.end),
        ],
      );
    }

    final change = _ratingChange;
    return Column(
      children: [
        Table(
          columnWidths: const {
            0: FlexColumnWidth(1.5),
            1: FlexColumnWidth(),
            2: FlexColumnWidth(1.2),
          },
          children: [
            row('', l.player(s, 0), l.player(s, 1), head: true),
            if (s.target > 1)
              row(l.matchTo(s.target), '${s.score[0]}', '${s.score[1]}'),
            row(l.accuracy, accuracy(0), accuracy(1)),
            row(l.diceLuck, luck(0), luck(1)),
          ],
        ),
        if (against && change != null) ...[
          const Divider(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(l.rating, style: const TextStyle(color: Tone.muted, fontSize: 16)),
              ),
              Text(
                '${_store.rating}  (${change > 0 ? '+' : '−'}${change.abs()})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onBack, required this.menu});

  final String title;
  final VoidCallback onBack;
  final Widget menu;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        IconButton(
          tooltip: L.of(context).home,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        menu,
      ],
    ),
  );
}

class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({
    required this.state,
    required this.player,
    required this.showPips,
    this.stacked = false,
  });

  final MatchState state;
  final int player;
  final bool showPips;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final store = Services.of(context).store;
    final theme = BoardTheme.byId(store.boardId);
    final paint = player == 0 ? theme.light : theme.dark;
    final active = state.phase != Phase.opening &&
        state.phase != Phase.gameOver &&
        state.turn == player;
    final human = state.isHuman(player);
    final name = l.player(state, player);
    final dot = Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: paint.base,
        shape: BoxShape.circle,
        border: Border.all(color: active ? Tone.saffron : paint.edge, width: active ? 3 : 2),
      ),
    );
    final title = Text(
      human ? name : '$name, ${l.level(state.level).toLowerCase()}',
      overflow: TextOverflow.ellipsis,
      maxLines: stacked ? 2 : 1,
      style: TextStyle(
        fontSize: 15,
        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        color: active ? Tone.ivory : Tone.muted,
      ),
    );
    final numbers = [
      if (showPips) l.pips(state.pips(player)),
      if (state.target > 1) l.matchPoints(state.score[player]),
    ].join(stacked ? '\n' : '  ');
    final info = Text(
      numbers,
      style: const TextStyle(
        color: Tone.muted,
        fontSize: 14,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
    if (stacked) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: player == 0 ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [dot, title, info],
        ),
      );
    }
    return SizedBox(
      height: 36,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 10,
          children: [dot, Expanded(child: title), info],
        ),
      ),
    );
  }
}

class _CubeOffer extends StatelessWidget {
  const _CubeOffer({
    required this.text,
    required this.body,
    required this.onTake,
    required this.onDrop,
    required this.stacked,
  });

  final String text;
  final String body;
  final VoidCallback onTake;
  final VoidCallback onDrop;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final take = FilledButton(onPressed: onTake, child: Text(l.take));
    final drop = OutlinedButton(onPressed: onDrop, child: Text(l.drop));
    return Column(
      mainAxisSize: stacked ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(text, style: Theme.of(context).textTheme.titleMedium),
        Text(body, style: const TextStyle(color: Tone.muted, fontSize: 14)),
        if (stacked) ...[
          drop,
          take,
        ] else
          Row(
            spacing: 10,
            children: [Expanded(child: drop), Expanded(child: take)],
          ),
      ],
    );
  }
}
