import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'app_icon.dart';
import 'doctor_card.dart';
import 'soft_ui.dart';

/// The clinic's doctors as cards. Tapping one opens the doctor's details.
class ClinicDoctors extends StatefulWidget {
  const ClinicDoctors({super.key, required this.clinicId, required this.clinic});

  final String clinicId;
  final Map<String, dynamic> clinic;

  @override
  State<ClinicDoctors> createState() => _ClinicDoctorsState();
}

class _ClinicDoctorsState extends State<ClinicDoctors> {
  late final _doctors = FirebaseFirestore.instance
      .collection('doctors')
      .where('clinicId', isEqualTo: widget.clinicId)
      .snapshots();
  final _departments = FirebaseFirestore.instance.collection('departments').snapshots();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _departments,
      builder: (context, departments) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _doctors,
        builder: (context, doctors) {
          if (doctors.hasError) {
            return const EmptyState(icon: AppIcons.doctor, text: 'تعذّر تحميل الأطباء');
          }
          if (!doctors.hasData) return const Center(child: CircularProgressIndicator());
          final names = {
            for (final d in departments.data?.docs ?? const [])
              d.id: d.data()['name'] as String? ?? '',
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('الأطباء'),
              if (doctors.data!.docs.isEmpty)
                const EmptyState(icon: AppIcons.doctor, text: 'لا يوجد أطباء بعد'),
              for (final d in doctors.data!.docs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DoctorCard(
                    doctorId: d.id,
                    data: d.data(),
                    clinic: widget.clinic,
                    department: names[d.data()['departmentId']] ?? '',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
