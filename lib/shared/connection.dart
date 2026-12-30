import 'package:cloud_firestore/cloud_firestore.dart';

/// Throws when the server can't be reached. Call it before a write that must not
/// wait: Firestore keeps offline writes and sends them later, so a booking could
/// look confirmed while the time is already taken.
Future<void> requireServer(DocumentReference<Map<String, dynamic>> ref) async {
  await ref.get(const GetOptions(source: Source.server)).timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
}
