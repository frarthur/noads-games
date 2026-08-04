import 'package:flutter/material.dart';
import 'package:sound_engine/sound_engine.dart';
import 'package:wallet_engine/wallet_engine.dart';

import '../../settings/app_settings.dart';
import '../players/players_screen.dart';
import '../stats/stats_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final balance = Wallet.instance.balance;

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.monetization_on),
              title: const Text('Portefeuille'),
              subtitle: Text('$balance pièces'),
            ),
          ),
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: AppSettings.themeNotifier,
              builder: (context, themeMode, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.dark_mode),
                      title: const Text('Thème'),
                      subtitle: Text(themeMode == ThemeMode.dark
                          ? 'Sombre'
                          : themeMode == ThemeMode.light
                              ? 'Clair'
                              : 'Système'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ThemeBtn(label: 'Sun\nClair', value: 'light', selected: themeMode == ThemeMode.light),
                          _ThemeBtn(label: 'Auto\nSyst', value: 'system', selected: themeMode == ThemeMode.system),
                          _ThemeBtn(label: 'Moon\nSombre', value: 'dark', selected: themeMode == ThemeMode.dark),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Card(
            child: ValueListenableBuilder<Locale>(
              valueListenable: AppSettings.localeNotifier,
              builder: (context, locale, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: const Text('Langue'),
                      subtitle: Text(locale.languageCode.toUpperCase()),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: ['fr', 'en', 'es', 'de', 'it'].map((code) {
                          final selected = locale.languageCode == code;
                          return _LangBtn(label: code.toUpperCase(), code: code, selected: selected);
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Joueurs'),
              subtitle: const Text('Gérer les profils des joueurs'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlayersScreen())),
            ),
          ),
          Card(
            child: StatefulBuilder(
              builder: (context, setLocalState) => SwitchListTile(
                secondary: const Icon(Icons.volume_up),
                title: const Text('Sons'),
                subtitle: const Text('Effets sonores et vibrations'),
                value: SoundManager.enabled,
                onChanged: (v) { SoundManager.setEnabled(v); setLocalState(() {}); },
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Statistiques et succès'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StatsScreen())),
            ),
          ),
          Card(
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('NoAds Games'),
              subtitle: Text('v0.1.0 • Jeux hors ligne, sans pub'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeBtn extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  const _ThemeBtn({required this.label, required this.value, required this.selected});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppSettings.setTheme(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300),
        ),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: selected ? FontWeight.bold : null)),
      ),
    );
  }
}

class _LangBtn extends StatelessWidget {
  final String label, code;
  final bool selected;
  const _LangBtn({required this.label, required this.code, required this.selected});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppSettings.setLocale(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300),
        ),
        child: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.bold : null)),
      ),
    );
  }
}
