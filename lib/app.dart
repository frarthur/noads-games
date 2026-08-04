import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'src/features/home/home_screen.dart';
import 'src/l10n/app_localizations.dart';
import 'src/settings/app_settings.dart';
import 'src/theme/app_theme.dart';

class NoAdsGamesApp extends StatelessWidget {
  const NoAdsGamesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppSettings.themeNotifier,
      builder: (context, themeMode, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: AppSettings.localeNotifier,
          builder: (context, locale, _) {
            return MaterialApp(
              title: 'NoAds Games',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              locale: locale,
              supportedLocales: const [
                Locale('fr'),
                Locale('en'),
                Locale('es'),
                Locale('de'),
                Locale('it'),
              ],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const HomeScreen(),
            );
          },
        );
      },
    );
  }
}
