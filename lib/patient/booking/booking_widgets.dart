import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/soft_ui.dart';
import 'slot_math.dart';

/// One day in the horizontal day picker.
class DayChip extends StatelessWidget {
  const DayChip({super.key, required this.day, required this.selected, required this.onTap});

  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = day.year == now.year && day.month == now.month && day.day == now.day;
    final color = selected ? Colors.white : kInk;
    return Material(
      color: selected ? kTeal : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          width: 82,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(isToday ? 'اليوم' : weekdayName(day), style: TextStyle(color: color, fontSize: 13)),
              Text('${day.day}', style: TextStyle(color: color, fontSize: 21, fontWeight: FontWeight.w800)),
              Text(monthName(day), style: TextStyle(color: color, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Free and taken times for one day, split into morning and evening.
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.busy,
    required this.selected,
    required this.onPick,
  });

  final List<DateTime> slots;
  final Set<int> busy;
  final DateTime? selected;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final morning = [for (final s in slots) if (s.hour < 12) s];
    final evening = [for (final s in slots) if (s.hour >= 12) s];
    return Column(
      children: [
        if (morning.isNotEmpty) _period(AppIcons.sun, 'الفترة الصباحية', morning),
        if (evening.isNotEmpty) _period(AppIcons.moon, 'الفترة المسائية', evening),
      ],
    );
  }

  Widget _period(AppIcons icon, String title, List<DateTime> times) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIcon(icon, size: 20),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 14),
            GridView.extent(
              maxCrossAxisExtent: 130,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.2,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final s in times)
                  _slot(s, busy.contains(s.millisecondsSinceEpoch), s == selected),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slot(DateTime s, bool taken, bool on) {
    return Material(
      color: on ? kTeal : taken ? const Color(0xFFEEF2F5) : Colors.white,
      shape: StadiumBorder(side: BorderSide(color: on ? kTeal : kLine)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: taken ? null : () => onPick(s),
        child: Center(
          child: Text(
            timeLabel(s),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: on ? Colors.white : taken ? const Color(0xFF566A72) : kInk,
              decoration: taken ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom bar: a short summary on one side and the main button on the other.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.text, required this.button, required this.onPressed});

  final String text;
  final String button;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 12,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  disabledBackgroundColor: const Color(0xFFE3EBED),
                  disabledForegroundColor: const Color(0xFF566A72),
                  minimumSize: const Size(130, 52),
                ),
                onPressed: onPressed,
                child: Text(button),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
