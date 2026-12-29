import 'package:flutter/widgets.dart';

import '../game/ai_service.dart';
import 'ads.dart';
import 'shop.dart';
import 'sound.dart';
import 'store.dart';

class Services {
  const Services({
    required this.store,
    required this.ai,
    required this.sound,
    required this.ads,
    required this.shop,
  });

  final Store store;
  final AiService ai;
  final Sound sound;
  final Ads ads;
  final Shop shop;

  static Services of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ServicesScope>()!.services;
}

class ServicesScope extends InheritedWidget {
  const ServicesScope({super.key, required this.services, required super.child});

  final Services services;

  @override
  bool updateShouldNotify(ServicesScope old) => old.services != services;
}
