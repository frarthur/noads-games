import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  static final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
  static final localeNotifier = ValueNotifier<Locale>(const Locale('fr'));

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString('theme') ?? 'system';
    themeNotifier.value = t == 'dark'
        ? ThemeMode.dark
        : t == 'light'
            ? ThemeMode.light
            : ThemeMode.system;
    final l = prefs.getString('locale') ?? 'fr';
    localeNotifier.value = Locale(l);
  }

  static Future<void> setTheme(String mode) async {
    final t = mode == 'dark'
        ? ThemeMode.dark
        : mode == 'light'
            ? ThemeMode.light
            : ThemeMode.system;
    themeNotifier.value = t;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', mode);
  }

  static Future<void> setLocale(String code) async {
    localeNotifier.value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', code);
  }
}
