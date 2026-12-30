import 'package:flutter/material.dart';

import '../../shared/fee.dart';
import '../booking/booking_page.dart';
import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'clinic_hours.dart';
import 'photo_avatar.dart';
import 'soft_ui.dart';

/// Opens the doctor's details over the current page.
void showDoctorSheet(
  BuildContext context, {
  required String doctorId,
  required Map<String, dynamic> data,
  required Map<String, dynamic> clinic,
  required String department,
}) {
  showModalBottomSheet<void>(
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
  );
}

/// Doctor details in a bottom sheet: photo, department, price, about, and hours.
class DoctorSheet extends StatelessWidget {
  const DoctorSheet({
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

  /// Closes the sheet, then opens the booking page.
  void _book(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute(
        builder: (_) => BookingPage(doctorId: doctorId, doctor: data, clinic: clinic),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final about = data['about'] as String? ?? '';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PhotoAvatar(photo: data['photo'] as String? ?? '', size: 78),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['name'] as String? ?? '',
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                    if (department.isNotEmpty) ...[const SizedBox(height: 4), Pill(department)],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Fact(feeText(data['price']), 'سعر الكشف'),
              const SizedBox(width: 12),
              _Fact('${data['slotMinutes']} دقيقة', 'مدة الموعد'),
            ],
          ),
          if (about.isNotEmpty) ...[
            const SizedBox(height: 8),
            const SectionTitle('نبذة عن الطبيب'),
            Text(about, style: const TextStyle(color: kMuted, height: 1.8)),
          ],
          const SizedBox(height: 16),
          ClinicHours(hours: hoursOf(data)),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: () => _book(context),
            icon: const AppIcon(AppIcons.calendar, color: Colors.white),
            label: const Text('اختر الموعد'),
          ),
        ],
      ),
    );
  }
}

/// A value over its label in a small tile.
class _Fact extends StatelessWidget {
  const _Fact(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE9F8F6),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
