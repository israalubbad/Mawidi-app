import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Clinic account details: email and approval status.
class ClinicSettings extends StatelessWidget {
  const ClinicSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('الإعدادات', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('clinics')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            final status = snapshot.data?.data()?['status'] as String? ?? '';
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Row(label: 'الإيميل', value: user.email ?? ''),
                    const Divider(height: 28),
                    _Row(label: 'حالة الحساب', value: _statusText(status)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _statusText(String status) => switch (status) {
        'approved' => 'مفعّل',
        'blocked' => 'موقوف',
        'pending' => 'بانتظار الموافقة',
        _ => '—',
      };
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}
