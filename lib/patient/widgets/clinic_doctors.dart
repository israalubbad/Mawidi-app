import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'doctor_sheet.dart';
import 'photo_avatar.dart';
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
                  child: _DoctorCard(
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

/// Photo, name, department, and the doctor's next working hours.
class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctorId,
    required this.data,
    required this.clinic,
    required this.department,
  });

  final String doctorId;
  final Map<String, dynamic> data;
  final Map<String, dynamic> clinic;
  final String department;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => DoctorSheet(
          doctorId: doctorId,
          data: data,
          clinic: clinic,
          department: department,
        ),
      ),
      child: Row(
        children: [
          PhotoAvatar(photo: data['photo'] as String? ?? '', size: 62),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name'] as String? ?? '',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                if (department.isNotEmpty)
                  Text(department, style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7)),
                IconLine(AppIcons.clock, nextShift(hoursOf(data), DateTime.now())),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Pill('احجز', color: Colors.white, background: Color(0xFF0B4F4A)),
        ],
      ),
    );
  }
}
