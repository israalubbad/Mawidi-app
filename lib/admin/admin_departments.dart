import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../shared/default_departments.dart';
import '../shared/department_icons.dart';
import 'admin_department_dialog.dart';

/// Admin catalog of departments. Clinics pick from this list when they add a doctor.
class AdminDepartments extends StatelessWidget {
  const AdminDepartments({super.key});

  /// Writes the starter list in one batch, so either all of it or none is saved.
  Future<void> _seedDefaults() async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    for (final dept in defaultDepartments) {
      batch.set(db.collection('departments').doc(), {
        'name': dept.name,
        'icon': dept.icon,
      });
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
            return Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('إضافة الأقسام الافتراضية'),
                onPressed: () => _seedDefaults(),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final d = docs[i].data();
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFD9F5F1),
                    child: Icon(
                      departmentIcon(d['icon'] as String?),
                      color: const Color(0xFF115E59),
                    ),
                  ),
                  title: Text(d['name'] as String? ?? ''),
                  trailing: IconButton(
                    tooltip: 'حذف القسم',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => docs[i].reference.delete(),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('قسم جديد'),
        onPressed: () async {
          final dept = await showDepartmentDialog(context);
          if (dept == null) return;
          await FirebaseFirestore.instance.collection('departments').add(dept);
        },
      ),
    );
  }
}
