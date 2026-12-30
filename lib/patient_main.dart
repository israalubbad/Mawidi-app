import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'patient/area/patient_area.dart';
import 'patient/patient_app.dart';

/// Entry point for the patient app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await PatientArea.load();
  runApp(const PatientApp());
}
