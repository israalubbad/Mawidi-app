import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../shared/date_format.dart';
import '../../shared/stat_card.dart';
import '../clinic_data.dart';
import '../widgets/booking_tile.dart';

/// Clinic home: today's numbers and the next upcoming bookings.
class ClinicHome extends StatelessWidget {
  const ClinicHome({super.key});

  DateTime _startOf(Map<String, dynamic> b) =>
      (b['start'] as Timestamp).toDate();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final theme = Theme.of(context);
    return StreamBuilder<DocSnapshots>(
      stream: clinicBookings(uid),
      builder: (context, bookingSnap) {
        if (bookingSnap.hasError) {
          return const Center(child: Text('ما قدرنا نجيب الحجوزات'));
        }
        if (!bookingSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final now = DateTime.now();
        final active = [
          for (final d in bookingSnap.data!.docs)
            if (d.data()['status'] == 'confirmed') d.data(),
        ];
        final upcoming = active
            .where((b) => _startOf(b).isAfter(now))
            .toList()
          ..sort((a, b) => _startOf(a).compareTo(_startOf(b)));
        final today = active.where((b) => isSameDay(_startOf(b), now)).length;

        return StreamBuilder<DocSnapshots>(
          stream: clinicDoctors(uid),
          builder: (context, doctorSnap) {
            final doctors = doctorSnap.data?.docs.length ?? 0;
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('الرئيسية', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    StatCard(
                      label: 'الأطباء',
                      value: doctors,
                      icon: Icons.medical_services_outlined,
                    ),
                    StatCard(
                      label: 'حجوزات اليوم',
                      value: today,
                      icon: Icons.today_outlined,
                    ),
                    StatCard(
                      label: 'حجوزات قادمة',
                      value: upcoming.length,
                      icon: Icons.event_note_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('أقرب الحجوزات', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                if (upcoming.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('ما في حجوزات قادمة'),
                    ),
                  )
                else
                  for (final b in upcoming.take(5)) ...[
                    BookingTile(data: b),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        );
      },
    );
  }
}
