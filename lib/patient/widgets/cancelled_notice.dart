import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../booking/booking_service.dart';
import '../booking/seen_cancellations.dart';
import 'cancelled_card.dart';

/// Watches the patient's bookings and shows a card when the clinic cancels one.
/// Takes no space when there is nothing new.
class CancelledNotice extends StatefulWidget {
  const CancelledNotice({super.key, required this.uid, required this.onRebook});

  final String uid;

  /// Opens the clinics, so the patient can choose another time.
  final VoidCallback onRebook;

  @override
  State<CancelledNotice> createState() => _CancelledNoticeState();
}

class _CancelledNoticeState extends State<CancelledNotice> {
  late final _bookings = BookingService.bookingsOf(widget.uid);

  @override
  void initState() {
    super.initState();
    SeenCancellations.load();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _bookings,
      builder: (context, snap) => ValueListenableBuilder(
        valueListenable: SeenCancellations.ids,
        builder: (context, seen, _) {
          if (seen == null) return const SizedBox.shrink();
          final fresh = [
            for (final d in snap.data?.docs ?? const [])
              if (SeenCancellations.needsNotice(d.id, d.data(), seen)) d,
          ];
          if (fresh.isEmpty) return const SizedBox.shrink();
          final doc = fresh.first;
          return CancelledCard(
            data: doc.data(),
            onClose: () => SeenCancellations.add(doc.id),
            onRebook: () {
              SeenCancellations.add(doc.id);
              widget.onRebook();
            },
          );
        },
      ),
    );
  }
}
