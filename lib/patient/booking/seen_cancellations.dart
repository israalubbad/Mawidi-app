import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'booking_service.dart';

/// Cancelled bookings the patient already knows about, kept on this device.
/// Only random booking ids are stored, never a name or a phone number.
class SeenCancellations {
  SeenCancellations._();

  static const _key = 'seen_cancellations';

  /// Null until loaded, so no notice flashes for a cancellation already seen.
  static final ValueNotifier<Set<String>?> ids = ValueNotifier(null);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    ids.value = {...?prefs.getStringList(_key)};
  }

  static Future<void> add(String id) => _save((seen) => seen..add(id));

  static Future<void> remove(String id) => _save((seen) => seen..remove(id));

  static Future<void> _save(Set<String> Function(Set<String>) change) async {
    if (ids.value == null) await load();
    final next = change({...ids.value!});
    ids.value = next;
    await (await SharedPreferences.getInstance()).setStringList(_key, next.toList());
  }

  /// Cancelled, not started yet, and not seen. An old appointment needs no notice.
  static bool needsNotice(String id, Map<String, dynamic> booking, Set<String> seen) =>
      booking['status'] == 'cancelled' &&
      BookingService.startOf(booking).isAfter(DateTime.now()) &&
      !seen.contains(id);
}
