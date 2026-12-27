import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Admin area: list all clinics and approve or block them.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الإدارة'),
        actions: [
          IconButton(
            tooltip: 'تسجيل خروج',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('clinics').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('ما قدرنا نجيب العيادات'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('ما في عيادات بعد'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _ClinicTile(id: docs[i].id, data: docs[i].data()),
          );
        },
      ),
    );
  }
}

class _ClinicTile extends StatelessWidget {
  const _ClinicTile({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;

  Future<void> _setStatus(String status) {
    return FirebaseFirestore.instance
        .collection('clinics')
        .doc(id)
        .update({'status': status});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = (data['name'] as String?)?.trim();
    final title = (name == null || name.isEmpty)
        ? (data['email'] as String? ?? id)
        : name;
    final status = data['status'] as String? ?? 'pending';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(data['email'] as String? ?? ''),
            const SizedBox(height: 4),
            Text(_statusText(status)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: status == 'approved'
                      ? null
                      : () => _setStatus('approved'),
                  child: const Text('موافقة'),
                ),
                OutlinedButton(
                  onPressed: status == 'blocked'
                      ? null
                      : () => _setStatus('blocked'),
                  child: const Text('إيقاف'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusText(String status) => switch (status) {
    'approved' => 'مفعّلة',
    'blocked' => 'موقوفة',
    _ => 'بانتظار الموافقة',
  };
}
