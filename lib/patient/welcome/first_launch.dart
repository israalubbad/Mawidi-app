import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on this device that the intro was shown. shared_preferences is not
/// encrypted, so only this flag is kept here and never any patient details.
class FirstLaunch {
  FirstLaunch._();

  static const _key = 'intro_seen';

  static Future<bool> introSeen() async =>
      (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  static Future<void> markIntroSeen() async =>
      (await SharedPreferences.getInstance()).setBool(_key, true);
}
