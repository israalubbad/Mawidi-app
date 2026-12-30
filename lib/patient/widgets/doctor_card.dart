import 'package:flutter/material.dart';

import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'doctor_sheet.dart';
import 'photo_avatar.dart';
import 'soft_ui.dart';

/// A doctor in a list: photo, name, department, and "book". Tap opens the details.
class DoctorCard extends StatelessWidget {
  const DoctorCard({
    super.key,
    required this.doctorId,
    required this.data,
    required this.clinic,
    required this.department,
    this.showClinic = false,
  });

  final String doctorId;
  final Map<String, dynamic> data;
  final Map<String, dynamic> clinic;
  final String department;

  /// Shows the clinic's name and area. Inside a clinic's page the hours show instead.
  final bool showClinic;

  @override
  Widget build(BuildContext context) {
    final details = [department, if (showClinic) '${clinic['name'] ?? ''}'];
    return SoftCard(
      padding: const EdgeInsets.all(14),
      onTap: () => showDoctorSheet(
        context,
        doctorId: doctorId,
        data: data,
        clinic: clinic,
        department: department,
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
                Text(
                  details.where((t) => t.isNotEmpty).join('، '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                ),
                showClinic
                    ? IconLine(AppIcons.pin, '${clinic['area'] ?? ''}')
                    : IconLine(AppIcons.clock, nextShift(hoursOf(data), DateTime.now())),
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
