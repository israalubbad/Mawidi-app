import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/patient_header.dart';
import '../widgets/soft_ui.dart';
import 'slot_math.dart';

/// Shown after a successful booking: the ticket code and the appointment details.
class TicketPage extends StatelessWidget {
  const TicketPage({
    super.key,
    required this.code,
    required this.doctorName,
    required this.clinicName,
    required this.address,
    required this.start,
  });

  final String code;
  final String doctorName;
  final String clinicName;
  final String address;
  final DateTime start;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ListView(
            padding: const EdgeInsets.all(20),
            shrinkWrap: true,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: kTeal,
                  child: AppIcon(AppIcons.check, size: 46, color: Colors.white, stroke: 2.4),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'تم تأكيد موعدك بنجاح!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'ستجد الموعد في "مواعيدي"، ويمكنك إلغاؤه من هناك',
                textAlign: TextAlign.center,
                style: TextStyle(color: kMuted, height: 1.7),
              ),
              const SizedBox(height: 20),
              _ticket(),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: const Text('العودة للرئيسية'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حجز موعد آخر مع الطبيب'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ticket() {
    const white = Colors.white;
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: PatientHeader(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('رقم الحجز', style: TextStyle(color: Color(0xFFCDE9E5))),
                ),
                Text(
                  code,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: white, fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const Divider(height: 28, color: Colors.white24),
            Text(
              doctorName,
              style: const TextStyle(color: white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(clinicName, style: const TextStyle(color: Color(0xFFCDE9E5), height: 1.8)),
            const SizedBox(height: 10),
            IconLine(AppIcons.calendar, dateLabel(start), color: white, bold: true),
            const SizedBox(height: 6),
            IconLine(AppIcons.clock, timeLabel(start), color: white, bold: true),
            const SizedBox(height: 6),
            IconLine(AppIcons.pin, address, color: white),
          ],
        ),
      ),
    );
  }
}
