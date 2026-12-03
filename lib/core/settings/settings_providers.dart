import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/presentation/auth_controller.dart';

const notificationsKey = 'settings_notifications';
const darkModeKey = 'settings_dark_mode';
const languageKey = 'settings_language';

final localeProvider = StateProvider<Locale>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  final code = preferences.getString(languageKey) ?? 'id';
  return Locale(code);
});

final notificationsProvider = StateProvider<bool>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return preferences.getBool(notificationsKey) ?? true;
});

final darkModeProvider = StateProvider<bool>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return preferences.getBool(darkModeKey) ?? false;
});

Future<void> saveNotifications(
  SharedPreferences preferences,
  bool value,
) {
  return preferences.setBool(notificationsKey, value);
}

Future<void> saveDarkMode(
  SharedPreferences preferences,
  bool value,
) {
  return preferences.setBool(darkModeKey, value);
}

Future<void> saveLanguage(
  SharedPreferences preferences,
  String code,
) {
  Intl.defaultLocale = code == 'en' ? 'en_US' : 'id_ID';
  return preferences.setString(languageKey, code);
}
