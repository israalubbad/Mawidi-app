import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../shared/connection.dart';
import 'patient_notice.dart';

typedef DocSnapshots = QuerySnapshot<Map<String, dynamic>>;

/// Live bookings that belong to this clinic. Sorting is done in the UI.
Stream<DocSnapshots> clinicBookings(String uid) {
  return FirebaseFirestore.instance
      .collection('bookings')
      .where('clinicId', isEqualTo: uid)
      .snapshots();
}

/// Live doctors that belong to this clinic.
Stream<DocSnapshots> clinicDoctors(String uid) {
  return FirebaseFirestore.instance
      .collection('doctors')
      .where('clinicId', isEqualTo: uid)
      .snapshots();
}

/// Cancels a booking and frees its slot in one batch.
/// The busy doc id is "doctorId_startMillis", as the app writes it when booking.
Future<void> cancelBooking(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
  await requireServer(doc.reference);
  final data = doc.data();
  final start = (data['start'] as Timestamp).toDate();
  final db = FirebaseFirestore.instance;
  final batch = db.batch();
  batch.update(doc.reference, {'status': 'cancelled'});
  batch.delete(
    db.collection('busy').doc('${data['doctorId']}_${start.millisecondsSinceEpoch}'),
  );
  await batch.commit();
  unawaited(notifyPatient(doc.id));
}
