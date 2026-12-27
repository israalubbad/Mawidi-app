import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../shared/stat_card.dart';
import 'admin_widgets.dart';

/// Home page of the admin panel: counts and a status chart.
class AdminOverview extends StatelessWidget {
  const AdminOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: allClinics(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('ما قدرنا نجيب البيانات'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final statuses = [
          for (final d in snapshot.data!.docs)
            d.data()['status'] as String? ?? 'pending',
        ];
        final approved = statuses.where((s) => s == 'approved').length;
        final pending = statuses.where((s) => s == 'pending').length;
        final blocked = statuses.where((s) => s == 'blocked').length;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'لوحة التحكم',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                StatCard(
                  label: 'كل العيادات',
                  value: statuses.length,
                  icon: Icons.apartment_outlined,
                ),
                StatCard(
                  label: 'مفعّلة',
                  value: approved,
                  icon: Icons.verified_outlined,
                ),
                StatCard(
                  label: 'بانتظار الموافقة',
                  value: pending,
                  icon: Icons.hourglass_top_rounded,
                ),
                StatCard(
                  label: 'موقوفة',
                  value: blocked,
                  icon: Icons.block_outlined,
                ),
              ],
            ),
            const SizedBox(height: 24),
            StatusChart(
              approved: approved,
              pending: pending,
              blocked: blocked,
            ),
          ],
        );
      },
    );
  }
}
