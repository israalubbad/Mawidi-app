import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Asks our server to notify the patient that their booking was cancelled.
/// The booking is already cancelled, so a failure here is only logged.
Future<void> notifyPatient(String bookingId) async {
  final url = dotenv.isInitialized ? (dotenv.env['NOTIFY_URL'] ?? '') : '';
  if (url.isEmpty) return;
  try {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    final response = await http
        .post(
          Uri.parse(url),
          headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
          body: jsonEncode({'bookingId': bookingId}),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) debugPrint('Notify patient: ${response.statusCode}');
  } catch (e) {
    debugPrint('Notify patient: $e');
  }
}
