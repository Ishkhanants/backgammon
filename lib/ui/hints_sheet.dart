import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/ads.dart';
import '../services/services.dart';
import 'look.dart';
import 'premium_screen.dart';

/// Offered when today's hints are used up: watch an ad, or go Premium.
class HintsSheet extends StatefulWidget {
  const HintsSheet({super.key});

  /// True if the player has a hint to spend afterwards.
  static Future<bool> show(BuildContext context) async =>
      await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 520),
        builder: (_) => const HintsSheet(),
      ) ??
      false;

  @override
  State<HintsSheet> createState() => _HintsSheetState();
}

class _HintsSheetState extends State<HintsSheet> {
  late final Services _app = Services.of(context);
  bool _busy = false;
  bool _unavailable = false;

  Future<void> _watch() async {
    setState(() {
      _busy = true;
      _unavailable = false;
    });
    final earned = await _app.ads.earnReward();
    if (earned ?? false) _app.store.addBonusHints(Ads.hintsPerReward);
    if (!mounted) return;
    if (earned ?? false) return Navigator.pop(context, true);
    setState(() {
      _busy = false;
      _unavailable = earned == null;
    });
  }

  Future<void> _premium() async {
    await PremiumScreen.open(context);
    if (mounted && _app.store.premium) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.hintsGone, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            _unavailable ? l.adUnavailable : l.hintsGoneBody,
            style: const TextStyle(color: Tone.muted, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _watch,
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l.watchAd, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _busy ? null : _premium,
            child: Text('${l.premium}: ${l.premiumHints.toLowerCase()}', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
