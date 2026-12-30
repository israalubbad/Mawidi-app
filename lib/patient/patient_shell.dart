import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../shared/app_theme.dart';
import 'pages/account_page.dart';
import 'pages/clinics_page.dart';
import 'pages/connecting_page.dart';
import 'pages/home_page.dart';
import 'pages/my_bookings_page.dart';
import 'widgets/app_icon.dart';
import 'widgets/cancelled_notice.dart';

/// Bottom navigation for the patient app: home, clinics, appointments, account.
/// The tabs rebuild when the account changes, so no page keeps old data.
class PatientShell extends StatefulWidget {
  const PatientShell({super.key});

  @override
  State<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends State<PatientShell> {
  int _index = 0;
  static const _tabs = [
    (AppIcons.home, 'الرئيسية'),
    (AppIcons.doctor, 'العيادات'),
    (AppIcons.calendar, 'مواعيدي'),
    (AppIcons.user, 'حسابي'),
  ];

  final _users = FirebaseAuth.instance.userChanges();

  void _open(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _users,
      builder: (context, snap) {
        final user = snap.data ?? FirebaseAuth.instance.currentUser;
        if (user == null) return const ConnectingPage();
        return Scaffold(
          body: IndexedStack(
            key: ValueKey(user.uid),
            index: _index,
            children: [
              HomePage(uid: user.uid, onOpenTab: _open),
              const ClinicsPage(),
              MyBookingsPage(uid: user.uid, onBrowse: () => _open(1)),
              AccountPage(user: user, onOpenBookings: () => _open(2)),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Above the tabs, so a cancellation is seen from any of them.
              CancelledNotice(
                key: ValueKey(user.uid),
                uid: user.uid,
                onRebook: () => _open(1),
              ),
              _bar(),
            ],
          ),
        );
      },
    );
  }

  Widget _bar() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: Color(0x14115E59), blurRadius: 20, offset: Offset(0, -4))],
      ),
      child: NavigationBar(
        height: 72,
        surfaceTintColor: Colors.transparent,
        selectedIndex: _index,
        onDestinationSelected: _open,
        destinations: [
          for (final (icon, label) in _tabs)
            NavigationDestination(
              icon: AppIcon(icon, size: 24, color: const Color(0xFF526970)),
              selectedIcon: AppIcon(icon, size: 24, color: kTeal, stroke: 2),
              label: label,
            ),
        ],
      ),
    );
  }
}
