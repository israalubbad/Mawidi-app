import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../booking/booking_service.dart';
import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'photo_avatar.dart';
import 'soft_ui.dart';

/// The patient's closest upcoming appointment. Takes no space when there is none.
class NextBooking extends StatefulWidget {
  const NextBooking({super.key, required this.uid, required this.onTap});

  final String uid;
  final VoidCallback onTap;

  @override
  State<NextBooking> createState() => _NextBookingState();
}

class _NextBookingState extends State<NextBooking> {
  late final _bookings = BookingService.bookingsOf(widget.uid);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _bookings,
      builder: (context, snap) {
        final upcoming = [
          for (final d in snap.data?.docs ?? const [])
            if (BookingService.isUpcoming(d.data())) d.data(),
        ]..sort((a, b) => BookingService.startOf(a).compareTo(BookingService.startOf(b)));
        if (upcoming.isEmpty) return const SizedBox.shrink();
        final next = upcoming.first;
        final start = BookingService.startOf(next);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('موعدك القادم'),
            const SizedBox(height: 4),
            SoftCard(
              padding: const EdgeInsets.all(14),
              onTap: widget.onTap,
              child: Row(
                children: [
                  const PhotoAvatar(size: 54),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${next['doctorName']}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${next['clinicName']}',
                          style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                        ),
                        IconLine(AppIcons.calendar, '${dateLabel(start)}، ${timeLabel(start)}'),
                      ],
                    ),
                  ),
                  const AppIcon(AppIcons.forward, size: 18, stroke: 2.2),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
