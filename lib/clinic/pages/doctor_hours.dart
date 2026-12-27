import 'package:flutter/material.dart';

/// The days a doctor can work, in the order they show on screen.
const workDays = [
  ('sun', 'الأحد'),
  ('mon', 'الإثنين'),
  ('tue', 'الثلاثاء'),
  ('wed', 'الأربعاء'),
  ('thu', 'الخميس'),
  ('fri', 'الجمعة'),
  ('sat', 'السبت'),
];

/// Hours are stored as 24-hour "HH:MM-HH:MM". People see 12-hour times.
final _rangePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d-([01]\d|2[0-3]):[0-5]\d$');

/// True when the text is a valid stored range, like 09:00-13:00.
bool isValidRange(String text) => _rangePattern.hasMatch(text);

/// True when the range ends after it starts.
bool isOrderedRange(String text) {
  if (!isValidRange(text)) return false;
  final parts = text.split('-');
  return _minutes(parseHm(parts[0])) < _minutes(parseHm(parts[1]));
}

/// Parses "HH:MM" into a TimeOfDay.
TimeOfDay parseHm(String text) {
  final parts = text.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

/// Formats a TimeOfDay as 24-hour "HH:MM" for storage.
String toHm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Shows a TimeOfDay for people, like 1:00 PM.
String label12(TimeOfDay t) {
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final suffix = t.hour < 12 ? 'AM' : 'PM';
  return '$hour:${t.minute.toString().padLeft(2, '0')} $suffix';
}

int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

/// Edits a doctor's weekly hours. The result maps a day key to "HH:MM-HH:MM".
/// A day that is off is missing from the map.
class HoursEditor extends StatefulWidget {
  const HoursEditor({super.key, required this.hours, required this.onChanged});

  final Map<String, String> hours;
  final ValueChanged<Map<String, String>> onChanged;

  @override
  State<HoursEditor> createState() => _HoursEditorState();
}

class _HoursEditorState extends State<HoursEditor> {
  late final Map<String, String> _hours = Map.of(widget.hours);

  void _notify() => widget.onChanged(Map.of(_hours));

  void _toggle(String day, bool on) {
    setState(() {
      if (on) {
        _hours[day] = '09:00-13:00';
      } else {
        _hours.remove(day);
      }
    });
    _notify();
  }

  /// Opens the clock for the start or end of one day.
  Future<void> _pick(String day, {required bool isStart}) async {
    final parts = _hours[day]!.split('-');
    final picked = await showTimePicker(
      context: context,
      initialTime: parseHm(isStart ? parts[0] : parts[1]),
    );
    if (picked == null) return;
    setState(() {
      _hours[day] = isStart
          ? '${toHm(picked)}-${parts[1]}'
          : '${parts[0]}-${toHm(picked)}';
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (key, label) in workDays)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 72, child: Text(label)),
                Switch(
                  value: _hours.containsKey(key),
                  onChanged: (on) => _toggle(key, on),
                ),
                const SizedBox(width: 8),
                if (_hours.containsKey(key)) ...[
                  _TimeButton(
                    time: _hours[key]!.split('-')[0],
                    onTap: () => _pick(key, isStart: true),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text('إلى'),
                  ),
                  _TimeButton(
                    time: _hours[key]!.split('-')[1],
                    onTap: () => _pick(key, isStart: false),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.time, required this.onTap});

  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.schedule_rounded, size: 16),
      label: Text(label12(parseHm(time))),
    );
  }
}
