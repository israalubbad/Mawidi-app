import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../admin/admin_shell.dart';
import '../shared/app_theme.dart';
import 'clinic_auth_page.dart';
import 'clinic_shell.dart';
import 'pending_approval_page.dart';

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موعدي للعيادات',
      debugShowCheckedModeBanner: false,
      theme: mawidiTheme(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const _AuthGate(),
    );
  }
}

/// Admins (accounts with a document in "admins") get the admin area.
/// Everyone else goes to the clinic approval gate.
class _RoleGate extends StatelessWidget {
  const _RoleGate({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('admins')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return _ApprovalGate(uid: uid);
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data!.exists
            ? const AdminShell()
            : _ApprovalGate(uid: uid);
      },
    );
  }
}

/// Shows the clinic shell only after an admin has approved the clinic.
/// Until then, the clinic sees the waiting page.
class _ApprovalGate extends StatelessWidget {
  const _ApprovalGate({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('clinics')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const PendingApprovalPage();
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final status = snapshot.data!.data()?['status'];
        return status == 'approved'
            ? const ClinicShell()
            : const PendingApprovalPage();
      },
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
        final user = snapshot.data;
        return user == null
            ? const ClinicAuthPage()
            : _RoleGate(uid: user.uid);
      },
    );
  }
}
