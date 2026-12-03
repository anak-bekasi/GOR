import 'package:flutter_test/flutter_test.dart';
import 'package:gor_booking/core/settings/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings values are persisted in SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await saveNotifications(preferences, false);
    await saveDarkMode(preferences, true);
    await saveLanguage(preferences, 'en');

    expect(preferences.getBool(notificationsKey), isFalse);
    expect(preferences.getBool(darkModeKey), isTrue);
    expect(preferences.getString(languageKey), 'en');
  });
}
