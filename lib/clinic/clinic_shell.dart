import 'package:flutter/material.dart';

import '../shared/app_shell.dart';
import '../shared/offline_banner.dart';
import 'clinic_session.dart';
import 'pages/bookings_page.dart';
import 'pages/doctors_page.dart';
import 'pages/home_page.dart';
import 'pages/settings_page.dart';

/// Main layout for the clinic website.
class ClinicShell extends StatelessWidget {
  const ClinicShell({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: const [
        ShellDestination('الرئيسية', Icons.dashboard_outlined),
        ShellDestination('الأطباء', Icons.medical_services_outlined),
        ShellDestination('الحجوزات', Icons.event_note_outlined),
        ShellDestination('الإعدادات', Icons.settings_outlined),
      ],
      pages: const [
        ClinicHome(),
        DoctorsPage(),
        BookingsPage(),
        ClinicSettings(),
      ],
      banner: const OfflineBanner(),
      onSignOut: signOutClinic,
    );
  }
}
