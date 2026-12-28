import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../booking/slot_math.dart';
import '../widgets/app_icon.dart';
import '../widgets/clinic_doctors.dart';
import '../widgets/clinic_hours.dart';
import '../widgets/patient_bar.dart';
import '../widgets/photo_avatar.dart';
import '../widgets/soft_ui.dart';

/// One clinic: address and phone, its doctors, and opening hours.
class ClinicPage extends StatefulWidget {
  const ClinicPage({super.key, required this.clinicId, required this.clinicName});

  final String clinicId;
  final String clinicName;

  @override
  State<ClinicPage> createState() => _ClinicPageState();
}

class _ClinicPageState extends State<ClinicPage> {
  late final _clinic =
      FirebaseFirestore.instance.collection('clinics').doc(widget.clinicId).snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientTopBar(title: widget.clinicName, onBack: () => Navigator.pop(context)),
          Expanded(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _clinic,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const EmptyState(icon: AppIcons.clinic, text: 'تعذّر تحميل العيادة');
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final clinic = snap.data!.data() ?? {};
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  children: [
                    _InfoCard(clinic: clinic),
                    const SizedBox(height: 12),
                    ClinicDoctors(clinicId: widget.clinicId, clinic: clinic),
                    const SizedBox(height: 8),
                    ClinicHours(hours: hoursOf(clinic)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Clinic photo with its area, address, and phone number.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.clinic});

  final Map<String, dynamic> clinic;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Row(
        children: [
          PhotoAvatar(photo: clinic['photo'] as String? ?? '', size: 82, icon: AppIcons.clinic),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clinic['area'] as String? ?? '',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                IconLine(AppIcons.pin, clinic['address'] as String? ?? ''),
                const SizedBox(height: 2),
                IconLine(AppIcons.phone, clinic['phone'] as String? ?? ''),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
