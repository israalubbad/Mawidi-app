import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'doctor_dialog.dart';

/// Lists this clinic's doctors, with their department and fee, and lets it add or delete them.
class DoctorsPage extends StatelessWidget {
  const DoctorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('doctors')
            .where('clinicId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('ما قدرنا نجيب الأطباء'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('ما أضفتي أطباء بعد'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final d = docs[i].data();
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.medical_services_outlined),
                  title: Text(d['name'] as String? ?? ''),
                  subtitle: Text(
                    'السعر ${d['price']} · موعد كل ${d['slotMinutes']} دقيقة',
                  ),
                  trailing: IconButton(
                    tooltip: 'حذف الطبيب',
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
        label: const Text('طبيب جديد'),
        onPressed: () async {
          final doctor = await showDoctorDialog(context, uid);
          if (doctor == null) return;
          await FirebaseFirestore.instance.collection('doctors').add(doctor);
        },
      ),
    );
  }
}
