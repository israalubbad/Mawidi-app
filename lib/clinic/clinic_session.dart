import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../shared/reload.dart';

/// Keeps the clinic's data in this browser, so it opens fast and stays readable
/// without internet. Call once at startup, before any other Firestore use.
Future<void> startSavedData() async {
  final db = FirebaseFirestore.instance;
  db.settings = const Settings(
    persistenceEnabled: true,
    webPersistentTabManager: WebPersistentMultipleTabManager(),
  );
  // Saved bookings hold patient names and phones, so nothing stays on the
  // computer once nobody is signed in.
  if (await FirebaseAuth.instance.authStateChanges().first != null) return;
  try {
    await db.clearPersistence();
  } catch (e) {
    debugPrint('Saved data was not cleared: $e');
  }
}

/// Signs out, then reloads so [startSavedData] clears the saved data.
Future<void> signOutClinic() async {
  await FirebaseAuth.instance.signOut();
  reloadPage();
}
