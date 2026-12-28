import 'package:flutter/material.dart';

import '../booking/booking_service.dart';
import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'photo_avatar.dart';
import 'soft_ui.dart';

const _danger = Color(0xFFB42318);

/// One appointment. When [onCancel] is set, it shows the cancel button.
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.data, this.onCancel});

  final Map<String, dynamic> data;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final start = BookingService.startOf(data);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const PhotoAvatar(size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data['doctorName']}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${data['clinicName']}',
                        style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                      ),
                    ],
                  ),
                ),
                _status(),
              ],
            ),
            const Divider(height: 24, color: Color(0xFFE6EEF0)),
            IconLine(AppIcons.calendar, '${dateLabel(start)}، ${timeLabel(start)}', bold: true),
            const SizedBox(height: 4),
            IconLine(AppIcons.pin, '${data['address']}'),
            const SizedBox(height: 4),
            IconLine(AppIcons.check, 'رقم الحجز \u2066${data['code']}\u2069'),
            if (onCancel != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _danger,
                  side: const BorderSide(color: Color(0xFFF1C9C5)),
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: onCancel,
                child: const Text('إلغاء الموعد'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _status() {
    if (data['status'] == 'cancelled') {
      return const Pill('ملغي', color: _danger, background: Color(0xFFFDECEA));
    }
    if (BookingService.isUpcoming(data)) return const Pill('مؤكد');
    return const Pill('منتهي', color: kMuted, background: Color(0xFFEEF2F5));
  }
}
