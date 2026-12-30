import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../push/push_messages.dart';
import '../widgets/app_icon.dart';
import '../widgets/patient_bar.dart';
import '../widgets/soft_ui.dart';
import 'login_page.dart';

/// Account tab. Signing in is optional: guests can browse and book, and an
/// account only lets them see their appointments on another device.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.user, required this.onOpenBookings});

  final User user;
  final VoidCallback onOpenBookings;

  @override
  Widget build(BuildContext context) {
    final guest = user.isAnonymous;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PatientTopBar(title: 'حسابي'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              SoftCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Color(0xFFD9F5F1),
                      child: AppIcon(AppIcons.user, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guest ? 'أهلًا بك' : 'حسابي في موعدي',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            guest ? 'يمكنك الحجز بدون حساب' : user.email ?? '',
                            style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Row(icon: AppIcons.calendar, text: 'مواعيدي', onTap: onOpenBookings),
              const SizedBox(height: 14),
              if (guest)
                _Row(
                  icon: AppIcons.lock,
                  text: 'تسجيل الدخول أو إنشاء حساب',
                  onTap: () => _openLogin(context),
                )
              else
                _Row(icon: AppIcons.logout, text: 'تسجيل الخروج', onTap: () => _signOut(context)),
            ],
          ),
        ),
      ],
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => LoginPage(canGoBack: true, onDone: () => Navigator.pop(context)),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('تسجيل الخروج؟'),
        content: const Text('مواعيدك محفوظة في حسابك، وستظهر عند الدخول مرة أخرى.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('رجوع')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
    // The app then opens a new guest account by itself.
    if (ok != true) return;
    await PushMessages.forget();
    await FirebaseAuth.instance.signOut();
  }
}

/// A tappable row with an icon and an arrow.
class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text, required this.onTap});

  final AppIcons icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      child: Row(
        children: [
          AppIcon(icon),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700))),
          const AppIcon(AppIcons.forward, size: 18, stroke: 2.2),
        ],
      ),
    );
  }
}
