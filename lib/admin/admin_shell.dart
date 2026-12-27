import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../shared/app_shell.dart';
import 'admin_clinics.dart';
import 'admin_overview.dart';
import 'admin_settings.dart';

/// Admin control panel: overview, users (clinics), and settings.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      destinations: const [
        ShellDestination('الرئيسية', Icons.dashboard_outlined),
        ShellDestination('المستخدمين', Icons.people_alt_outlined),
        ShellDestination('الإعدادات', Icons.settings_outlined),
      ],
      pages: const [
        AdminOverview(),
        AdminClinics(),
        AdminSettings(),
      ],
      onSignOut: () => FirebaseAuth.instance.signOut(),
    );
  }
}
