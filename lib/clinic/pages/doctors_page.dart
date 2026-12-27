import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../clinic_data.dart';
import '../widgets/doctor_card.dart';
import 'doctor_dialog.dart';

/// Lists this clinic's doctors. Add, edit, and delete happen here.
class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  /// Department names by id, so each card can show its department.
  final Map<String, String> _departmentNames = {};

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    final snap = await FirebaseFirestore.instance.collection('departments').get();
    if (!mounted) return;
    setState(() {
      for (final d in snap.docs) {
        _departmentNames[d.id] = d.data()['name'] as String? ?? '';
      }
    });
  }

  Future<void> _save(
    String uid, [
    QueryDocumentSnapshot<Map<String, dynamic>>? doc,
  ]) async {
    final data = await showDoctorDialog(context, uid, existing: doc?.data());
    if (data == null) return;
    if (doc == null) {
      await FirebaseFirestore.instance.collection('doctors').add(data);
    } else {
      await doc.reference.update(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      body: StreamBuilder<DocSnapshots>(
        stream: clinicDoctors(uid),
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
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final d = docs[i].data();
              return DoctorCard(
                name: d['name'] as String? ?? '',
                departmentName:
                    _departmentNames[d['departmentId']] ?? 'بدون قسم',
                photo: d['photo'] as String? ?? '',
                price: d['price'] as int? ?? 0,
                slotMinutes: d['slotMinutes'] as int? ?? 30,
                onEdit: () => _save(uid, docs[i]),
                onDelete: () => docs[i].reference.delete(),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('طبيب جديد'),
        onPressed: () => _save(uid),
      ),
    );
  }
}
