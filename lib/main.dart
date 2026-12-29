import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'game/ai_service.dart';
import 'services/ads.dart';
import 'services/services.dart';
import 'services/shop.dart';
import 'services/sound.dart';
import 'services/store.dart';
import 'ui/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.open();
  final sound = Sound(store);
  final services = Services(
    store: store,
    ai: await IsolateAi.start(),
    sound: sound,
    ads: Ads(store),
    shop: Shop(store),
  );
  LicenseRegistry.addLicense(_fontLicences);
  runApp(BackgammonApp(services: services, home: const HomeScreen()));
  services.ads.start();
  await Future.wait([services.shop.start(), sound.load()]);
}

Stream<LicenseEntry> _fontLicences() async* {
  for (final (font, file) in const [
    ('Alegreya', 'Alegreya-OFL'),
    ('Noto Serif Armenian', 'NotoSerifArmenian-OFL'),
  ]) {
    yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/$file.txt'));
  }
}
