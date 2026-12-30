import 'package:flutter/material.dart';

import '../booking/booking_service.dart';
import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'soft_ui.dart';

const _danger = Color(0xFFB42318);

/// Tells the patient which appointment was cancelled and offers a new booking.
class CancelledCard extends StatelessWidget {
  const CancelledCard({
    super.key,
    required this.data,
    required this.onClose,
    required this.onRebook,
  });

  final Map<String, dynamic> data;
  final VoidCallback onClose;
  final VoidCallback onRebook;

  @override
  Widget build(BuildContext context) {
    final start = BookingService.startOf(data);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SoftCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(0xFFFDECEA),
                  child: AppIcon(AppIcons.calendar, color: _danger),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تم إلغاء موعدك',
                        style: TextStyle(color: _danger, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${data['doctorName']}، ${data['clinicName']}',
                        style: const TextStyle(fontSize: 13, height: 1.7),
                      ),
                      Text(
                        '${dateLabel(start)}، ${timeLabel(start)}',
                        style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(onPressed: onRebook, child: const Text('حجز موعد آخر')),
                ),
                const SizedBox(width: 8),
                TextButton(onPressed: onClose, child: const Text('حسنًا')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
