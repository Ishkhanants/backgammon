# Backgammon

Classic backgammon and Long Nardy for Android, written in Flutter. It plays offline against a
neural network or between two people on one device, and every roll can be checked after the game.

`PLAN.md` holds the product decisions, what is finished and what is left.

## Layout

| Path | Contents |
| --- | --- |
| `lib/engine/` | Rules, move generator, network, cube, fair dice. Pure Dart. |
| `lib/game/` | Match state, turn flow, the engine's isolate |
| `lib/services/` | Saved data, sound, ads, purchase, rating request |
| `lib/ui/` | Screens; the board itself is in `lib/ui/board/` |
| `tool/` | Trainer, strength benchmark, generators for art and store pictures |
| `store/` | Listing texts, graphics, privacy policy |

## Develop

```
flutter analyze
flutter test -j 4
flutter run
```

Run all tests from one `flutter test` command. Several at once collide in `build/test_cache` and
one of them hangs.

## Release

1. Create a signing key and `android/key.properties` (see `android/key.properties.example`).
2. Copy `config/release.example.json` to `config/release.json` and fill in the AdMob IDs and the
   address of the published privacy policy. Without this file the app shows Google's test ads.
3. In Play Console, create a one-time product with the ID `premium`.
4. Raise `version` in `pubspec.yaml`.
5. `flutter build appbundle --release --dart-define-from-file=config/release.json`
