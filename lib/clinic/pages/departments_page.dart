import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/department_icons.dart';

/// Read-only list of the departments the admin added. Clinics pick from these
/// when they add a doctor.
class DepartmentsPage extends StatelessWidget {
  const DepartmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('departments')
          .orderBy('name')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('ما قدرنا نجيب الأقسام'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('ما في أقسام بعد. الإدارة بتضيفها'));
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'الأقسام المتاحة. الإدارة بتضيفها، وإنتِ بتختاري القسم لكل طبيب.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final doc in docs)
                  SizedBox(
                    width: 220,
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          departmentIcon(doc.data()['icon'] as String?),
                          color: const Color(0xFF115E59),
                        ),
                        title: Text(doc.data()['name'] as String? ?? ''),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
