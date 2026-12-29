import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/services.dart';
import 'board/board_theme.dart';
import 'board/board_view.dart';
import 'look.dart';
import 'premium_screen.dart';

class BoardsScreen extends StatelessWidget {
  const BoardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final store = Services.of(context).store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(l.boards),
          actions: [
            if (!store.premium)
              TextButton(
                onPressed: () => PremiumScreen.open(context),
                child: Text(l.premium, style: const TextStyle(color: Tone.saffron)),
              ),
          ],
        ),
        body: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 480,
              mainAxisExtent: 330,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: BoardTheme.all.length,
            itemBuilder: (context, i) {
              final t = BoardTheme.all[i];
              final missing = math.max(0, t.winsToUnlock - store.unlockWins);
              final open = store.premium || missing == 0;
              final current = store.boardId == t.id;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: open
                          ? () => store.update(() => store.boardId = t.id)
                          : () => PremiumScreen.open(context),
                      child: Opacity(
                        opacity: open ? 1 : 0.55,
                        child: BoardPicture(theme: t, dice: const (3, 1)),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(t.name(l), style: Theme.of(context).textTheme.titleLarge),
                        ),
                        if (current)
                          Text(l.inUse, style: const TextStyle(color: Tone.saffron))
                        else if (open)
                          TextButton(
                            onPressed: () => store.update(() => store.boardId = t.id),
                            child: Text(l.useBoard),
                          )
                        else
                          Flexible(
                            child: Text(
                              l.unlockWins(missing),
                              textAlign: TextAlign.end,
                              style: const TextStyle(color: Tone.muted),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
