import 'package:flutter/material.dart';

import 'l10n/l10n.dart';
import 'services/services.dart';
import 'ui/look.dart';

class BackgammonApp extends StatelessWidget {
  const BackgammonApp({super.key, required this.services, required this.home});

  final Services services;
  final Widget home;

  @override
  Widget build(BuildContext context) => ServicesScope(
    services: services,
    child: ListenableBuilder(
      listenable: services.store,
      builder: (context, _) {
        final language = services.store.language;
        return MaterialApp(
          onGenerateTitle: (context) => L.of(context).appTitle,
          theme: appTheme(),
          debugShowCheckedModeBanner: false,
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          locale: language == null ? null : Locale(language),
          home: home,
        );
      },
    ),
  );
}
