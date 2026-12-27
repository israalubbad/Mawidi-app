import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../shared/app_shell.dart';

/// Main layout for the clinic website. The pages are placeholders for now.
class ClinicShell extends StatelessWidget {
  const ClinicShell({super.key});

  static const _destinations = [
    ShellDestination('الرئيسية', Icons.dashboard_outlined),
    ShellDestination('الأقسام', Icons.apartment_outlined),
    ShellDestination('الأطباء', Icons.medical_services_outlined),
    ShellDestination('الحجوزات', Icons.event_note_outlined),
    ShellDestination('الإعدادات', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: _destinations,
      pages: [
        for (final d in _destinations) Center(child: Text(d.label)),
      ],
      onSignOut: () => FirebaseAuth.instance.signOut(),
    );
  }
}
