import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'clinic_auth_page.dart';
import 'clinic_shell.dart';

/// Root of the clinic website. Shows the login page until a user is signed in.
class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موعدي للعيادات',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0E9AA7),
        useMaterial3: true,
      ),
      // The UI is in Arabic, so the whole app is laid out right-to-left.
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const _AuthGate(),
    );
  }
}

/// Switches between the login page and the clinic shell based on sign-in state.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data == null
            ? const ClinicAuthPage()
            : const ClinicShell();
      },
    );
  }
}
