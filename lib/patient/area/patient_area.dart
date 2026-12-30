import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/areas.dart';

/// The area the patient chose, kept on this device. Null means all areas.
/// The patient picks it by hand: the phone's real location is never read.
class PatientArea {
  PatientArea._();

  static const _key = 'patient_area';

  static final ValueNotifier<String?> current = ValueNotifier(null);

  static Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    current.value = kAreas.contains(saved) ? saved : null;
  }

  static Future<void> choose(String? area) async {
    current.value = area;
    final prefs = await SharedPreferences.getInstance();
    area == null ? await prefs.remove(_key) : await prefs.setString(_key, area);
  }
}
