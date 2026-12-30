import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../clinic_data.dart';
import '../widgets/booking_tile.dart';

/// All bookings of this clinic, split into upcoming, past, and cancelled.
/// The list can be searched by patient name and filtered by doctor.
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  String _filter = 'upcoming';
  String _query = '';
  String? _doctorId;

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
        final all = snapshot.data!.docs.toList();
        final now = DateTime.now();
        DateTime startOf(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
            (d.data()['start'] as Timestamp).toDate();
        bool ended(QueryDocumentSnapshot<Map<String, dynamic>> d) {
          final minutes = d.data()['minutes'] as int? ?? 30;
          return startOf(d).add(Duration(minutes: minutes)).isBefore(now);
        }

        // Doctors that appear in this clinic's bookings, for the filter.
        final doctors = <String, String>{
          for (final d in all)
            d.data()['doctorId'] as String? ?? '':
                d.data()['doctorName'] as String? ?? '',
        };
        final query = _query.trim().toLowerCase();

        final shown = all.where((d) {
          final data = d.data();
          final cancelled = data['status'] == 'cancelled';
          final stateOk = switch (_filter) {
            'cancelled' => cancelled,
            'past' => !cancelled && ended(d),
            _ => !cancelled && !ended(d),
          };
          final nameOk = query.isEmpty ||
              ((data['patientName'] as String?) ?? '').toLowerCase().contains(query);
          final doctorOk = _doctorId == null || data['doctorId'] == _doctorId;
          return stateOk && nameOk && doctorOk;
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'ابحثي باسم المريض',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String?>(
                    initialValue: _doctorId,
                    decoration: const InputDecoration(labelText: 'الدكتور'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('كل الأطباء'),
                      ),
                      for (final e in doctors.entries)
                        DropdownMenuItem<String?>(
                          value: e.key,
                          child: Text(e.value, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _doctorId = v),
                  ),
                ),
              ],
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
    try {
      await cancelBooking(doc);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ما انلغى الحجز. تأكدي من الإنترنت وجربي مرة ثانية')),
      );
    }
  }
}
