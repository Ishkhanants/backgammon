import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../game/game_controller.dart';
import 'store.dart';

/// Sound effects and vibration. Failure to play is never an error.
class Sound {
  Sound(this._store);

  final Store _store;
  final Map<Sfx, AudioPool> _pools = {};

  Future<void> load() async {
    try {
      // Mix with whatever the player is already listening to.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
      for (final s in Sfx.values) {
        _pools[s] = await AudioPool.createFromAsset(
          path: 'sfx/${s.name}.wav',
          maxPlayers: s == Sfx.move ? 3 : 1,
        );
      }
    } catch (_) {
      _pools.clear();
    }
  }

  void play(Sfx s) {
    if (_store.haptics) {
      switch (s) {
        case Sfx.move || Sfx.bearOff:
          HapticFeedback.selectionClick();
        case Sfx.hit || Sfx.cube:
          HapticFeedback.mediumImpact();
        case Sfx.dice:
          HapticFeedback.lightImpact();
        case Sfx.win || Sfx.lose:
          HapticFeedback.heavyImpact();
      }
    }
    if (_store.sound) {
      _pools[s]?.start().then((_) {}, onError: (_) {});
    }
  }
}
