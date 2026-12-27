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

/// Accepts a range like 09:00-13:00.
final _rangePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d-([01]\d|2[0-3]):[0-5]\d$');

bool isValidRange(String text) => _rangePattern.hasMatch(text);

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

  void _setDay(String day, bool on) {
    setState(() {
      if (on) {
        _hours[day] = '09:00-13:00';
      } else {
        _hours.remove(day);
      }
    });
    widget.onChanged(Map.of(_hours));
  }

  void _setRange(String day, String text) {
    _hours[day] = text.trim();
    widget.onChanged(Map.of(_hours));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (key, label) in workDays)
          Row(
            children: [
              SizedBox(width: 80, child: Text(label)),
              Switch(
                value: _hours.containsKey(key),
                onChanged: (on) => _setDay(key, on),
              ),
              if (_hours.containsKey(key))
                Expanded(
                  child: TextFormField(
                    initialValue: _hours[key],
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: '09:00-13:00',
                      isDense: true,
                    ),
                    onChanged: (text) => _setRange(key, text),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
