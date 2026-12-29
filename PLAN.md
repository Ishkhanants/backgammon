# Build plan

Work is split into phases. Each one ends with `flutter analyze` clean, all tests
passing and this file updated, so a new session can start at the first unticked box.

## Product decisions
- Classic backgammon (matches 1/3/5/7, doubling cube, Crawford) and Long Nardy.
- Offline first: versus computer (5 levels), two players on one device, daily challenge.
- Dice are fixed by a committed seed (SHA-256) and can be checked after the game.
  The engine never receives the seed. "Rigged dice" is the top complaint about rivals.
- No chips, wagering or loot boxes: stays clear of Play's simulated-gambling rules.
- Money: one-time `premium` purchase (no ads, all boards, unlimited hints); rewarded ad =
  +3 hints; banner on the home screen only, never beside the board; interstitials only when
  leaving the score screen (after 3 games, at least 4 min apart). Play forbids full-screen
  ads at the start of a game, so never tie one to a "start" button.
- Boards: walnut, emerald (free), carpet, tuff, midnight (10/25/50 wins or Premium).
- Languages: English, Russian, Armenian, Turkish.
- Application ID `com.ishkhanants.backgammon` (permanent once published; confirm first).

## Phases
- [x] **0. Core.** Rules engine, fair dice, cube, match state, controller, store, assets.
- [ ] **1. AI.** Trained and installed in `assets/ai/` (674k classic, 238k nardy games).
      Classic openings match book play. Win rate against Hard, classic / nardy:
      Beginner 4% / 2%, Easy 14% / 7%, Medium 35% / 22%. No retuning needed.
      LEFT: on an idle machine, `bench.exe <variant> 60 8 expert` to prove that Expert beats
      Hard (26 nardy games gave 0.23 +- 0.26, which proves nothing); optionally train nardy longer.
- [x] **2. Game screen.** Checked at four sizes.
- [x] **3. Other screens.** Checked in four languages on a small phone and in landscape.
- [x] **4. Services.** Ads, consent, purchase, rating prompt, banner, hints offer, licences,
      privacy entries. Uses Google's test ads until `config/release.json` exists.
- [ ] **5. Device check.** The debug APK builds. LEFT: run it on an emulator in portrait and
      landscape: Armenian text, sound, test ads, consent, speed of Expert, app icon, launch
      screen. `DustCreek_Test` with `-read-only -port 5590` was free; the other emulators
      belong to other projects.
- [ ] **6. Release.** Done: icons, dark launch screen, signing setup, listing texts in four
      languages, screenshots (en, ru, tr), feature graphic, privacy policy text, README.
      LEFT: build the release bundle once; Armenian screenshots from a device; publish the
      privacy policy (replace CONTACT_EMAIL first).

## Needed from the owner
AdMob IDs, a signing key, the `premium` product in Play Console, a contact address for the
privacy policy, and a native speaker's read of the Russian, Armenian and Turkish texts.

## Notes for the next session
- Run tests with one command, `flutter test -j 4`. Separate `flutter test` processes collide
  in `build/test_cache` and one hangs.
- `flutter pub add` fails on this machine (space in the Flutter path): edit `pubspec.yaml`.
- Real Python: `%LOCALAPPDATA%\Python\bin\python.exe` (numpy, scipy, Pillow, fontTools).
- Trainer: `dart compile exe tool/train.dart -o train.exe`, then
  `train.exe <classic|nardy> <minutes> <workers> <out.bin> [resume.bin]`.
- Screenshots: `SHOTS=<dir>` in the environment makes the screen tests write PNGs.
- `timeout` kills only the wrapper of `flutter` on Windows, not its children: stop leftovers
  by process id, and only your own. Other projects' builds and emulators share this machine.
- Work is on the local branch `app`; nothing has been pushed.
- `flutter analyze` (about 75 s) and `flutter test -j 4` do not depend on each other: run them side by side.
