import 'package:flutter/material.dart';

import '../engine/ai.dart';
import '../engine/board.dart';
import '../engine/fair_dice.dart';
import '../game/match_state.dart';
import '../l10n/l10n.dart';
import '../services/services.dart';
import '../services/store.dart';
import 'board/board_theme.dart';
import 'board/board_view.dart';
import 'boards_screen.dart';
import 'game_screen.dart';
import 'home_banner.dart';
import 'look.dart';
import 'new_game_sheet.dart';
import 'premium_screen.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

/// A lively middle-game position for the picture on the home screen.
const _heroSides = [
  [0, 0, 0, 0, 2, 2, 4, 2, 2, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 2, 4, 0, 3, 0, 1, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0],
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static void _push(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _newGame(BuildContext context, GameMode mode) async {
    final match = await NewGameSheet.show(context, mode);
    if (match != null && context.mounted) await GameScreen.open(context, match);
  }

  void _daily(BuildContext context) => GameScreen.open(
    context,
    MatchState(
      variant: Variant.classic,
      mode: GameMode.daily,
      level: AiLevel.hard,
      target: 1,
      dice: FairDice.daily(DateTime.now()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final store = Services.of(context).store;
    final upright = MediaQuery.orientationOf(context) == Orientation.portrait;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        bottomNavigationBar: upright && !store.premium ? const HomeBanner() : null,
        body: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth > box.maxHeight) {
              return Row(
                children: [
                  Expanded(child: _Hero(store: store, fade: Alignment.centerRight)),
                  Expanded(
                    child: SafeArea(
                      left: false,
                      child: Center(child: SingleChildScrollView(child: _choices(context, store))),
                    ),
                  ),
                ],
              );
            }
            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: box.maxHeight * 0.40,
                    child: _Hero(store: store, fade: Alignment.bottomCenter),
                  ),
                  Center(child: _choices(context, store)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _choices(BuildContext context, Store store) {
    final l = L.of(context);
    final saved = store.loadMatch();
    final streak = store.currentDailyStreak();
    final done = store.dailyDone();
    final computer = Text(l.playComputer);
    void play() => _newGame(context, GameMode.computer);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (saved != null) ...[
              FilledButton(
                onPressed: () => GameScreen.open(context, saved),
                child: Text(l.continueGame),
              ),
              OutlinedButton(onPressed: play, child: computer),
            ] else
              FilledButton(onPressed: play, child: computer),
            OutlinedButton(
              onPressed: () => _newGame(context, GameMode.twoPlayers),
              child: Text(l.twoPlayers),
            ),
            Material(
              color: Tone.panel,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                enabled: !done,
                onTap: done ? null : () => _daily(context),
                leading: Icon(
                  done ? Icons.event_available : Icons.today,
                  color: Tone.saffron,
                ),
                title: Text(l.dailyChallenge, style: const TextStyle(color: Tone.ivory)),
                subtitle: Text(
                  [
                    done ? l.dailyDone : l.dailyBody,
                    if (streak > 0) l.streakDays(streak),
                  ].join(' '),
                  style: const TextStyle(color: Tone.muted),
                ),
              ),
            ),
            const SizedBox(height: 2),
            _link(context, Icons.grid_view, l.boards, const BoardsScreen()),
            _link(context, Icons.bar_chart, l.statistics, const StatsScreen()),
            _link(context, Icons.menu_book, l.howToPlay, const RulesScreen()),
            _link(context, Icons.tune, l.settings, const SettingsScreen()),
            if (!store.premium)
              _link(context, Icons.star_outline, l.premium, const PremiumScreen()),
          ],
        ),
      ),
    );
  }

  Widget _link(BuildContext context, IconData icon, String label, Widget screen) => TextButton.icon(
    onPressed: () => _push(context, screen),
    style: TextButton.styleFrom(
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 16),
    ),
    icon: Icon(icon, color: Tone.muted, size: 22),
    label: Padding(padding: const EdgeInsets.only(left: 8), child: Text(label)),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.store, required this.fade});

  final Store store;
  final Alignment fade;

  /// Darkens the picture towards [end].
  static Widget _shade(Alignment end, double strength) => Positioned(
    // One pixel too far, or the board's edge shows as a hairline.
    left: 0,
    top: 0,
    right: -1,
    bottom: -1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: -end,
          end: end,
          stops: const [0.35, 0.98],
          colors: [Tone.night.withValues(alpha: 0), Tone.night.withValues(alpha: strength)],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        // The board runs off the edges, as if you were leaning over it.
        final w = box.maxWidth * 1.5, h = w * 0.86;
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            ClipRect(
              child: OverflowBox(
                alignment: Alignment.bottomRight,
                minWidth: w,
                maxWidth: w,
                minHeight: h,
                maxHeight: h,
                child: BoardPicture(
                  theme: BoardTheme.byId(store.boardId),
                  sides: _heroSides,
                  dice: const (6, 5),
                ),
              ),
            ),
            _shade(fade, 1),
            // In landscape the title would otherwise lie on ivory checkers.
            if (fade != Alignment.bottomCenter) _shade(Alignment.bottomCenter, 0.9),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appTitle,
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                        fontSize: 46,
                        shadows: const [Shadow(blurRadius: 14)],
                      ),
                    ),
                    Text(
                      '${l.rating} ${store.rating}',
                      style: const TextStyle(fontSize: 16, shadows: [Shadow(blurRadius: 8)]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
