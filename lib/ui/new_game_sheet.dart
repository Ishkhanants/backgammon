import 'package:flutter/material.dart';

import '../engine/ai.dart';
import '../engine/board.dart';
import '../game/match_state.dart';
import '../l10n/l10n.dart';
import '../services/services.dart';
import 'look.dart';
import 'names.dart';

class NewGameSheet extends StatefulWidget {
  const NewGameSheet({super.key, required this.mode});

  final GameMode mode;

  static Future<MatchState?> show(BuildContext context, GameMode mode) =>
      showModalBottomSheet<MatchState>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 520),
        builder: (_) => NewGameSheet(mode: mode),
      );

  @override
  State<NewGameSheet> createState() => _NewGameSheetState();
}

class _NewGameSheetState extends State<NewGameSheet> {
  late final _store = Services.of(context).store;
  late Variant _variant = _store.lastVariant;
  late AiLevel _level = _store.lastLevel;
  late int _target = _store.lastTarget;

  void _start() {
    _store.update(() {
      _store
        ..lastVariant = _variant
        ..lastLevel = _level
        ..lastTarget = _target;
    });
    Navigator.pop(
      context,
      MatchState(variant: _variant, mode: widget.mode, level: _level, target: _target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final choices = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.mode == GameMode.computer ? l.playComputer : l.twoPlayers,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          _group(l.game, [
            for (final v in Variant.values)
              _chip(l.variant(v), _variant == v, () => _variant = v),
          ]),
          const SizedBox(height: 8),
          Text(
            _variant == Variant.classic ? l.classicHint : l.nardyHint,
            style: const TextStyle(color: Tone.muted, height: 1.4),
          ),
          if (widget.mode == GameMode.computer)
            _group(l.opponent, [
              for (final a in AiLevel.values)
                _chip(l.level(a), _level == a, () => _level = a),
            ]),
          _group(l.matchLength, [
            for (final n in const [1, 3, 5, 7])
              _chip(l.matchPoints(n), _target == n, () => _target = n),
          ]),
        ],
      ),
    );
    // The choices scroll in landscape; the button must stay in sight.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: choices),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: FilledButton(onPressed: _start, child: Text(l.start)),
        ),
      ],
    );
  }

  Widget _group(String label, List<Widget> chips) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(label, style: const TextStyle(color: Tone.muted, fontSize: 14)),
        Wrap(spacing: 8, children: chips),
      ],
    ),
  );

  Widget _chip(String label, bool selected, VoidCallback pick) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    onSelected: (_) => setState(pick),
    labelStyle: TextStyle(color: selected ? Tone.night : Tone.ivory, fontSize: 15),
    selectedColor: Tone.saffron,
    backgroundColor: Tone.raised,
    side: BorderSide.none,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
  );
}
