import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../services/services.dart';
import '../services/store.dart';
import 'look.dart';

/// Set in `config/release.json`; Play requires the link before release.
const privacyPolicyUrl = String.fromEnvironment('PRIVACY_URL');

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _languages = {
    'en': 'English',
    'hy': 'Հայերեն',
    'ru': 'Русский',
    'tr': 'Türkçe',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final Services(store: s, :ads) = Services.of(context);
    final choice = Theme.of(context).textTheme.bodyLarge;
    Widget toggle(String title, bool value, void Function(bool) set, [String? body]) => SwitchListTile(
      title: Text(title),
      subtitle: body == null ? null : Text(body, style: const TextStyle(color: Tone.muted)),
      value: value,
      activeTrackColor: Tone.madder,
      onChanged: (v) => s.update(() => set(v)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([s, ads]),
          builder: (context, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                children: [
                  ListTile(
                    title: Text(l.language),
                    trailing: DropdownButton<String?>(
                      value: s.language,
                      style: choice,
                      underline: const SizedBox.shrink(),
                      dropdownColor: Tone.raised,
                      items: [
                        DropdownMenuItem(child: Text(l.systemLanguage)),
                        for (final e in _languages.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => s.update(() => s.language = v),
                    ),
                  ),
                  ListTile(
                    title: Text(l.speed),
                    trailing: DropdownButton<Speed>(
                      value: s.speed,
                      style: choice,
                      underline: const SizedBox.shrink(),
                      dropdownColor: Tone.raised,
                      items: [
                        for (final v in Speed.values)
                          DropdownMenuItem(
                            value: v,
                            child: Text(switch (v) {
                              Speed.slow => l.speedSlow,
                              Speed.normal => l.speedNormal,
                              Speed.fast => l.speedFast,
                            }),
                          ),
                      ],
                      onChanged: (v) => s.update(() => s.speed = v ?? s.speed),
                    ),
                  ),
                  toggle(l.sound, s.sound, (v) => s.sound = v),
                  toggle(l.haptics, s.haptics, (v) => s.haptics = v),
                  const Divider(),
                  toggle(l.oneTap, s.oneTap, (v) => s.oneTap = v, l.oneTapBody),
                  toggle(l.autoForced, s.autoForced, (v) => s.autoForced = v),
                  toggle(l.autoRoll, s.autoRoll, (v) => s.autoRoll = v),
                  toggle(l.autoConfirm, s.autoConfirm, (v) => s.autoConfirm = v),
                  toggle(l.showPips, s.showPips, (v) => s.showPips = v),
                  const Divider(),
                  if (ads.privacyOptions)
                    ListTile(title: Text(l.adPrivacy), onTap: ads.showPrivacyOptions),
                  if (privacyPolicyUrl.isNotEmpty)
                    ListTile(
                      title: Text(l.privacyPolicy),
                      onTap: () => launchUrl(
                        Uri.parse(privacyPolicyUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ListTile(
                    title: Text(l.fontLicences),
                    onTap: () => showLicensePage(context: context, applicationName: l.appTitle),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
