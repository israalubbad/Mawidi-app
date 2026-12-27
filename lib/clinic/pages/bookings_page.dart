import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../clinic_data.dart';
import '../widgets/booking_tile.dart';

/// All bookings of this clinic, split into upcoming, past, and cancelled.
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  String _filter = 'upcoming';

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocSnapshots>(
      stream: clinicBookings(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('ما قدرنا نجيب الحجوزات'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs.toList();
        final now = DateTime.now();
        DateTime startOf(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
            (d.data()['start'] as Timestamp).toDate();
        bool ended(QueryDocumentSnapshot<Map<String, dynamic>> d) {
          final minutes = d.data()['minutes'] as int? ?? 30;
          return startOf(d).add(Duration(minutes: minutes)).isBefore(now);
        }

        final shown = docs.where((d) {
          final cancelled = d.data()['status'] == 'cancelled';
          return switch (_filter) {
            'cancelled' => cancelled,
            'past' => !cancelled && ended(d),
            _ => !cancelled && !ended(d),
          };
        }).toList()
          ..sort((a, b) => _filter == 'past'
              ? startOf(b).compareTo(startOf(a))
              : startOf(a).compareTo(startOf(b)));

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'الحجوزات',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'upcoming', label: Text('القادمة')),
                ButtonSegment(value: 'past', label: Text('السابقة')),
                ButtonSegment(value: 'cancelled', label: Text('الملغاة')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('ما في حجوزات هنا'),
                ),
              )
            else
              for (final doc in shown) ...[
                BookingTile(
                  data: doc.data(),
                  onCancel: _filter == 'upcoming'
                      ? () => _confirmCancel(doc)
                      : null,
                ),
                const SizedBox(height: 10),
              ],
          ],
        );
      },
    );
  }

  Future<void> _confirmCancel(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الحجز؟'),
        content: const Text('الموعد بينفتح للمرضى بعد الإلغاء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لا'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('نعم، إلغاء'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await cancelBooking(doc);
  }
}
