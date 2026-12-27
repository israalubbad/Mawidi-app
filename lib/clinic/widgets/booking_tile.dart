import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/date_format.dart';

/// One booking row: patient, doctor, date and time, and its status.
/// Pass [onCancel] to show a cancel button on an upcoming booking.
class BookingTile extends StatelessWidget {
  const BookingTile({super.key, required this.data, this.onCancel});

  final Map<String, dynamic> data;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = (data['start'] as Timestamp).toDate();
    final cancelled = data['status'] == 'cancelled';
    final status = _status(cancelled, start, data['minutes'] as int? ?? 30);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFD9F5F1),
              child: Icon(
                Icons.event_available_outlined,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['patientName'] as String? ?? '',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${data['doctorName'] ?? ''} · '
                    '${dateText(start)} · ${timeText(start)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            _StatusChip(text: status.$1, color: status.$2),
            if (onCancel != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'إلغاء الحجز',
                icon: const Icon(Icons.close_rounded),
                onPressed: onCancel,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Label and color for the booking's state.
  (String, Color) _status(bool cancelled, DateTime start, int minutes) {
    if (cancelled) return ('ملغي', const Color(0xFFB42318));
    final end = start.add(Duration(minutes: minutes));
    if (end.isBefore(DateTime.now())) return ('منتهي', const Color(0xFF526970));
    return ('مؤكد', const Color(0xFF0F5F59));
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
