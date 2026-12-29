import 'package:flutter/material.dart';

import '../engine/board.dart';
import '../l10n/l10n.dart';
import 'look.dart';
import 'names.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key, this.initial = Variant.classic});

  final Variant initial;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: initial.index,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.howToPlay),
          bottom: TabBar(
            indicatorColor: Tone.saffron,
            labelColor: Tone.ivory,
            unselectedLabelColor: Tone.muted,
            dividerColor: Tone.line,
            tabs: [for (final v in Variant.values) Tab(text: l.variant(v))],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _page(context, [
                (l.rulesGoalTitle, l.rulesClassicGoal),
                (l.rulesMoveTitle, l.rulesClassicMove),
                (l.rulesHitTitle, l.rulesClassicHit),
                (l.rulesOffTitle, l.rulesOff),
                (l.rulesScoreTitle, l.rulesClassicScore),
              ]),
              _page(context, [
                (l.rulesGoalTitle, l.rulesNardyGoal),
                (l.rulesMoveTitle, l.rulesNardyMove),
                (l.rulesBlockTitle, l.rulesNardyBlock),
                (l.rulesOffTitle, l.rulesOff),
                (l.rulesScoreTitle, l.rulesNardyScore),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, List<(String, String)> parts) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final (title, body) in parts) ...[
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 22),
          ],
        ],
      ),
    ),
  );
}
