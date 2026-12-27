import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const _teal = Color(0xFF115E59);
const _mint = Color(0xFF5CC4B6);
const _danger = Color(0xFFB42318);
const _track = Color(0xFFEEF2F5);

/// Live list of every clinic document.
Stream<QuerySnapshot<Map<String, dynamic>>> allClinics() {
  return FirebaseFirestore.instance.collection('clinics').snapshots();
}

/// Small card with an icon, a big number, and a label.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 200,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _teal),
              const SizedBox(height: 12),
              Text('$value', style: theme.textTheme.headlineMedium),
              Text(label, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal bars that show how many clinics are in each status.
class StatusChart extends StatelessWidget {
  const StatusChart({
    super.key,
    required this.approved,
    required this.pending,
    required this.blocked,
  });

  final int approved;
  final int pending;
  final int blocked;

  @override
  Widget build(BuildContext context) {
    final total = approved + pending + blocked;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع حالة العيادات',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _Bar(label: 'مفعّلة', value: approved, total: total, color: _teal),
            _Bar(
              label: 'بانتظار الموافقة',
              value: pending,
              total: total,
              color: _mint,
            ),
            _Bar(label: 'موقوفة', value: blocked, total: total, color: _danger),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  final String label;
  final int value;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : value / total,
                minHeight: 14,
                color: color,
                backgroundColor: _track,
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text('$value', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
