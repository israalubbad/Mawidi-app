import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../shared/app_shell.dart';
import 'pages/departments_page.dart';
import 'pages/doctors_page.dart';

/// Main layout for the clinic website.
class ClinicShell extends StatelessWidget {
  const ClinicShell({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: const [
        ShellDestination('الرئيسية', Icons.dashboard_outlined),
        ShellDestination('الأقسام', Icons.apartment_outlined),
        ShellDestination('الأطباء', Icons.medical_services_outlined),
        ShellDestination('الحجوزات', Icons.event_note_outlined),
        ShellDestination('الإعدادات', Icons.settings_outlined),
      ],
      pages: const [
        Center(child: Text('الرئيسية — قريباً')),
        DepartmentsPage(),
        DoctorsPage(),
        Center(child: Text('الحجوزات — قريباً')),
        Center(child: Text('الإعدادات — قريباً')),
      ],
      onSignOut: () => FirebaseAuth.instance.signOut(),
    );
  }
}
