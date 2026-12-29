import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/match_state.dart';
import '../l10n/l10n.dart';
import 'look.dart';
import 'names.dart';

/// Shows the dice commitment and, once the game is over, the key and rolls.
class FairDiceSheet extends StatelessWidget {
  const FairDiceSheet({super.key, required this.match});

  final MatchState match;

  static Future<void> show(BuildContext context, MatchState match) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => FairDiceSheet(match: match),
  );

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    // The daily dice are the same for everyone, so their key stays hidden too.
    final over = match.phase == Phase.gameOver;
    const muted = TextStyle(color: Tone.muted, fontSize: 14, height: 1.45);
    Widget field(String label, String value, {bool code = true}) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: muted),
          const SizedBox(height: 2),
          SelectableText(
            value,
            style: TextStyle(fontSize: 15, fontFamily: code ? 'monospace' : null),
          ),
        ],
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.fairDice, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l.fairIntro, style: const TextStyle(fontSize: 16, height: 1.45)),
          field(l.fairCommit, match.fair.commitment),
          field(l.fairKey, over ? match.fair.seed : l.fairKeyHidden, code: over),
          if (over) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final (i, r) in match.rolls.indexed)
                  Text(
                    '${i + 1}: ${r.d1}-${r.d2}${r.player < 0 ? '' : ' ${l.player(match, r.player)}'}',
                    style: const TextStyle(fontSize: 14),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(l.fairHow, style: muted),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text: over ? '${match.fair.commitment}\n${match.fair.seed}' : match.fair.commitment,
                ),
              );
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.copied)));
            },
            child: Text(l.copy),
          ),
        ],
      ),
    );
  }
}
