import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/services.dart';
import '../services/shop.dart';
import 'board/board_theme.dart';
import 'board/board_view.dart';
import 'look.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PremiumScreen()),
  );

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  late final Shop _shop = Services.of(context).shop;

  @override
  void initState() {
    super.initState();
    _shop.load();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _buy() async {
    if (await _shop.load()) return _shop.buy();
    if (mounted) _say(L.of(context).storeUnavailable);
  }

  Future<void> _restore() async {
    final l = L.of(context);
    final reachable = await _shop.load();
    final active = await _shop.restore();
    if (!mounted || active) return;
    _say(reachable ? l.nothingToRestore : l.storeUnavailable);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final store = Services.of(context).store;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([store, _shop]),
          builder: (context, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  Text(
                    l.premiumTitle,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: BoardTheme.all.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => SizedBox(
                        width: 180,
                        child: BoardPicture(theme: BoardTheme.all[BoardTheme.all.length - 1 - i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final line in [l.premiumNoAds, l.premiumBoards, l.premiumHints])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        spacing: 12,
                        children: [
                          const Icon(Icons.check, color: Tone.saffron, size: 22),
                          Expanded(child: Text(line, style: const TextStyle(fontSize: 17))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  if (store.premium)
                    Text(l.premiumActive, style: Theme.of(context).textTheme.titleMedium)
                  else ...[
                    FilledButton(
                      onPressed: _shop.buying ? null : _buy,
                      child: Text(
                        _shop.product == null ? l.premium : l.buyFor(_shop.product!.price),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.premiumOnce,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Tone.muted),
                    ),
                    const SizedBox(height: 8),
                    TextButton(onPressed: _restore, child: Text(l.restore)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
