import 'package:flutter/material.dart';

import '../../clinic/pages/doctor_hours.dart';
import '../../shared/app_theme.dart';
import '../booking/slot_math.dart';
import 'app_icon.dart';
import 'soft_ui.dart';

/// Opening hours: today first, with a button that shows the whole week.
class ClinicHours extends StatefulWidget {
  const ClinicHours({super.key, required this.hours});

  final Map<String, String> hours;

  @override
  State<ClinicHours> createState() => _ClinicHoursState();
}

class _ClinicHoursState extends State<ClinicHours> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final today = dayKey(DateTime.now());
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AppIcon(AppIcons.clock, size: 20),
              SizedBox(width: 8),
              Text('ساعات العمل', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 6),
          if (_all)
            for (final (key, label) in workDays) _row(label, key, bold: key == today)
          else
            _row('اليوم', today, bold: true),
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all ? 'عرض اليوم فقط' : 'عرض كل الأيام'),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String key, {required bool bold}) {
    final range = rangeLabel(widget.hours[key]);
    final weight = bold ? FontWeight.w700 : FontWeight.w400;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontWeight: weight))),
          Text(
            range ?? 'مغلق',
            style: TextStyle(color: range == null ? kMuted : kTeal, fontWeight: weight),
          ),
        ],
      ),
    );
  }
}
