import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Settings page: shows which admin account is signed in.
class AdminSettings extends StatelessWidget {
  const AdminSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'الإعدادات',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.admin_panel_settings_outlined),
            title: const Text('حساب الأدمن'),
            subtitle: Text(user?.email ?? '—'),
          ),
        ),
      ],
    );
  }
}
