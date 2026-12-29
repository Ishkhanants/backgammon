import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../engine/ai.dart';
import '../engine/board.dart';
import '../l10n/l10n.dart';
import '../services/services.dart';
import '../services/store.dart';
import 'look.dart';
import 'names.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  Future<void> _reset(BuildContext context, Store store) async {
    final l = L.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.resetStats),
        content: Text(l.resetBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.reset, style: const TextStyle(color: Tone.saffron)),
          ),
        ],
      ),
    );
    if (sure ?? false) store.resetStats();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final store = Services.of(context).store;
    final title = Theme.of(context).textTheme.titleLarge;
    return Scaffold(
      appBar: AppBar(title: Text(l.statistics)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final played = [
              for (final v in Variant.values)
                for (final a in AiLevel.values)
                  if (store.records['${v.name}.${a.name}'] case final r?) (v, a, r),
            ];
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text('${store.rating}', style: Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 60)),
                    Text(l.rating, style: const TextStyle(color: Tone.muted, fontSize: 16)),
                    const SizedBox(height: 16),
                    _line(l.bestRating, '${store.bestRating}'),
                    _line(l.winStreak, '${store.winStreak}'),
                    _line(l.bestStreak, '${store.bestStreak}'),
                    _line(l.bestDaily, '${store.bestDaily}'),
                    const SizedBox(height: 28),
                    if (played.isEmpty && store.myDice.rolls == 0)
                      Text(l.noStats, style: const TextStyle(color: Tone.muted, fontSize: 16))
                    else ...[
                      if (played.isNotEmpty) ...[
                        Text(l.matches, style: title),
                        const SizedBox(height: 8),
                        for (final (v, a, r) in played)
                          _line('${l.variant(v)}, ${l.level(a).toLowerCase()}', l.wonOf(r[0], r[1])),
                        const SizedBox(height: 28),
                      ],
                      Text(l.diceChart, style: title),
                      const SizedBox(height: 16),
                      DiceChart(label: l.you, tally: store.myDice),
                      const SizedBox(height: 20),
                      DiceChart(label: l.computer, tally: store.theirDice),
                      const SizedBox(height: 12),
                      Text(l.diceExpected, style: const TextStyle(color: Tone.muted, height: 1.4)),
                      const SizedBox(height: 28),
                      OutlinedButton(
                        onPressed: () => _reset(context, store),
                        child: Text(l.resetStats),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      spacing: 12,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 16, color: Tone.muted))),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ],
    ),
  );
}

/// Share of each die face for one player, against the 1-in-6 line. Every bar
/// carries its value, so nothing depends on colour or on tapping.
class DiceChart extends StatelessWidget {
  const DiceChart({super.key, required this.label, required this.tally});

  final String label;
  final DiceTally tally;

  static const _height = 84.0;
  static const _top = 0.30;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = Localizations.localeOf(context).toString();
    final percent = NumberFormat.decimalPercentPattern(locale: locale, decimalDigits: 1);
    final total = tally.rolls * 2;
    double share(int face) => total == 0 ? 0 : tally.face(face) / total;
    const small = TextStyle(fontSize: 13, color: Tone.muted, fontFeatures: [FontFeature.tabularFigures()]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
            Text(
              [
                l.diceRolls(tally.rolls),
                if (tally.rolls > 0) l.diceDoubles(percent.format(tally.doubles / tally.rolls)),
              ].join(', '),
              style: small,
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: _height + 18,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: _height / 6 / _top,
                child: Container(height: 1, color: Tone.ivory.withValues(alpha: 0.55)),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var f = 1; f <= 6; f++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Interrupts the line so that it never crosses a number.
                          ColoredBox(
                            color: Tone.night,
                            child: Text(total == 0 ? '' : percent.format(share(f)), style: small),
                          ),
                          Container(
                            width: 26,
                            height: _height * (share(f) / _top).clamp(0.0, 1.0),
                            decoration: const BoxDecoration(
                              color: Color(0xFFC98A1F),
                              borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Container(height: 1, color: Tone.line),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var f = 1; f <= 6; f++)
              Expanded(child: Text('$f', textAlign: TextAlign.center, style: small)),
          ],
        ),
      ],
    );
  }
}
