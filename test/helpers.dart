import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:backgammon/app.dart';
import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/net.dart';
import 'package:backgammon/game/ai_service.dart';
import 'package:backgammon/services/ads.dart';
import 'package:backgammon/services/services.dart';
import 'package:backgammon/services/shop.dart';
import 'package:backgammon/services/sound.dart';
import 'package:backgammon/services/store.dart';
import 'package:backgammon/ui/board/board_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

LocalAi testAi({int seed = 1}) => LocalAi({
  for (final v in Variant.values) v: loadNet(v),
}, random: Random(seed));

Net loadNet(Variant v) {
  final f = File('assets/ai/${v.name}.bin');
  if (f.existsSync()) return Net.fromBytes(f.readAsBytesSync());
  return Net.over(Float32x4List(Net.floats ~/ 4))..randomize(Random(1));
}

Future<Store> testStore() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return Store.open();
}

const sizes = {
  'phone': Size(411, 914),
  'small': Size(360, 640),
  'wide': Size(840, 390),
  'tablet': Size(800, 1200),
};

/// [roboto] is a folder with another copy of Roboto, such as one with more letters.
Future<void> loadFonts({String? roboto}) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  Future<ByteData> file(String p) async => ByteData.sublistView(await File(p).readAsBytes());
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  await (FontLoader('Roboto')
        ..addFont(file('${roboto ?? fonts}/Roboto-Regular.ttf'))
        ..addFont(file('${roboto ?? fonts}/Roboto-Medium.ttf')))
      .load();
  await (FontLoader('MaterialIcons')..addFont(file('$fonts/MaterialIcons-Regular.otf'))).load();
  await (FontLoader('Alegreya')
        ..addFont(rootBundle.load('assets/fonts/Alegreya-Medium.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Alegreya-Bold.ttf')))
      .load();
  await (FontLoader('NotoSerifArmenian')
        ..addFont(rootBundle.load('assets/fonts/NotoSerifArmenian-Bold.ttf')))
      .load();
}

late Store store;
late Services services;

/// Fresh, silent app state for each test.
Future<void> resetApp() async {
  store = await testStore();
  store.update(() => store.sound = store.haptics = store.autoForced = false);
  services = Services(
    store: store,
    ai: testAi(),
    sound: Sound(store),
    ads: Ads(store),
    shop: Shop(store),
  );
}

Future<void> show(WidgetTester tester, Size size, Widget screen) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(() => Future.wait(BoardTheme.all.map(BoardArt.load)));
  await tester.pumpWidget(
    RepaintBoundary(child: BackgammonApp(services: services, home: screen)),
  );
  // The textures were decoded outside the fake clock; give the real event loop
  // a turn so that the widgets hear about it.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
  await tester.pump(const Duration(milliseconds: 100));
}

/// Texts on screen with a word too long for its line, which gets cut in two.
List<String> brokenWords(WidgetTester tester) => [
  for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText)))
    if (p.softWrap && p.getMinIntrinsicWidth(double.infinity) > p.size.width + 0.5)
      p.text.toPlainText(),
];

Future<void> shot(WidgetTester tester, String name, {double scale = 2}) async {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  final box = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
  await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: scale);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(Uint8List.sublistView(png!));
  });
}
