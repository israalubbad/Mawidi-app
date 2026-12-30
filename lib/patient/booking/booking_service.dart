import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../shared/connection.dart';
import 'seen_cancellations.dart';

/// Reads and writes patient bookings. Each booking is saved together with its
/// "busy" slot, so the same time can't be booked twice.
class BookingService {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> _busyRef(String doctorId, DateTime start) =>
      _db.collection('busy').doc('${doctorId}_${start.millisecondsSinceEpoch}');

  /// Start times already taken for one doctor, in milliseconds.
  static Stream<Set<int>> busyStarts(String doctorId) => _db
      .collection('busy')
      .where('doctorId', isEqualTo: doctorId)
      .snapshots()
      .map((s) => {
            for (final d in s.docs) (d.data()['start'] as Timestamp).millisecondsSinceEpoch,
          });

  /// All bookings made by one patient.
  static Stream<QuerySnapshot<Map<String, dynamic>>> bookingsOf(String uid) =>
      _db.collection('bookings').where('patientUid', isEqualTo: uid).snapshots();

  static DateTime startOf(Map<String, dynamic> booking) =>
      (booking['start'] as Timestamp).toDate();

  /// Confirmed and not started yet.
  static bool isUpcoming(Map<String, dynamic> booking) =>
      booking['status'] == 'confirmed' && startOf(booking).isAfter(DateTime.now());

  /// Name and phone from the patient's latest booking, so they are not typed again.
  static Future<(String, String)?> lastContact() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final snap = await _db.collection('bookings').where('patientUid', isEqualTo: user.uid).get();
    if (snap.docs.isEmpty) return null;
    final last = snap.docs
        .map((d) => d.data())
        .reduce((a, b) => startOf(a).isAfter(startOf(b)) ? a : b);
    return (last['patientName'] as String, last['phone'] as String);
  }

  /// Books one slot and returns the ticket code. The rules reject it if the slot
  /// was taken first.
  static Future<String> book({
    required String doctorId,
    required Map<String, dynamic> doctor,
    required Map<String, dynamic> clinic,
    required DateTime start,
    required String name,
    required String phone,
  }) async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user!;
    await requireServer(_db.collection('doctors').doc(doctorId));
    final booking = _db.collection('bookings').doc();
    final time = Timestamp.fromDate(start);
    final minutes = doctor['slotMinutes'] as int;
    final code = 'MW-${10000 + Random().nextInt(90000)}';
    final batch = _db.batch()
      ..set(booking, {
        'patientUid': user.uid,
        'code': code,
        'clinicId': doctor['clinicId'],
        'doctorId': doctorId,
        'doctorName': doctor['name'],
        'clinicName': clinic['name'],
        'address': clinic['address'],
        'price': doctor['price'],
        'start': time,
        'minutes': minutes,
        'patientName': name,
        'phone': phone,
        'status': 'confirmed',
      })
      ..set(_busyRef(doctorId, start), {
        'bookingId': booking.id,
        'clinicId': doctor['clinicId'],
        'doctorId': doctorId,
        'start': time,
        'minutes': minutes,
      });
    await batch.commit();
    return code;
  }

  /// Cancels a booking and frees its slot for others. The patient did this, so it
  /// is marked as seen first and no "cancelled" notice appears for it.
  static Future<void> cancel(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    await requireServer(doc.reference);
    final data = doc.data();
    final batch = _db.batch()
      ..update(doc.reference, {'status': 'cancelled'})
      ..delete(_busyRef(data['doctorId'] as String, startOf(data)));
    await SeenCancellations.add(doc.id);
    try {
      await batch.commit();
    } catch (_) {
      await SeenCancellations.remove(doc.id);
      rethrow;
    }
  }
}
