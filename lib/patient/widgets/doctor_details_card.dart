import 'package:flutter/material.dart';

import '../../shared/fee.dart';
import '../booking/booking_page.dart';
import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'doctor_sheet.dart';
import 'photo_avatar.dart';
import 'soft_ui.dart';

/// The larger doctor card from the prototype: photo, department, clinic, place,
/// next working hours, price, and a button that opens the available times.
class DoctorDetailsCard extends StatelessWidget {
  const DoctorDetailsCard({
    super.key,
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
      padding: const EdgeInsets.all(18),
      onTap: () => showDoctorSheet(
        context,
        doctorId: doctorId,
        data: data,
        clinic: clinic,
        department: department,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          const SizedBox(height: 12),
          IconLine(AppIcons.pin, '${clinic['area'] ?? ''}، ${clinic['address'] ?? ''}'),
          IconLine(AppIcons.clock, nextShift(hoursOf(data), DateTime.now())),
          const Divider(height: 28, color: Color(0xFFE8EEF1)),
          _footer(context),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        PhotoAvatar(photo: data['photo'] as String? ?? '', size: 68),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (department.isNotEmpty) Pill(department),
              const SizedBox(height: 3),
              Text(
                data['name'] as String? ?? '',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                clinic['name'] as String? ?? '',
                style: const TextStyle(color: kMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('سعر الكشف', style: TextStyle(color: kMuted, fontSize: 13)),
              Text(
                feeText(data['price']),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingPage(doctorId: doctorId, doctor: data, clinic: clinic),
            ),
          ),
          child: const Text('عرض المواعيد'),
        ),
      ],
    );
  }
}
