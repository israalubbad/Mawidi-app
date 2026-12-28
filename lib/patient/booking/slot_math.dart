import 'package:flutter/material.dart';

import '../../clinic/pages/doctor_hours.dart';

const _keys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _months = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

/// Firestore day key ("sun".."sat") for a date.
String dayKey(DateTime d) => _keys[d.weekday - 1];

String weekdayName(DateTime d) {
  final key = dayKey(d);
  return workDays.firstWhere((w) => w.$1 == key).$2;
}

String monthName(DateTime d) => _months[d.month - 1];

/// "الأحد 28 ديسمبر".
String dateLabel(DateTime d) => '${weekdayName(d)} ${d.day} ${monthName(d)}';

/// "9:30 ص" in the morning, "4:30 م" after noon.
String timeLabel(DateTime d) => _arabic12(TimeOfDay.fromDateTime(d));

String _arabic12(TimeOfDay t) {
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$hour:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'ص' : 'م'}';
}

/// Turns "09:00-13:00" into "9:00 ص - 1:00 م". Null when there are no valid hours.
String? rangeLabel(String? stored) {
  if (stored == null || !isOrderedRange(stored)) return null;
  final parts = stored.split('-');
  return '${_arabic12(parseHm(parts[0]))} - ${_arabic12(parseHm(parts[1]))}';
}

/// Short text for a doctor card: today's hours, or the next working day.
String nextShift(Map<String, String> hours, DateTime now) {
  for (final day in workingDays(hours, now, span: 8)) {
    final range = hours[dayKey(day)]!;
    final end = parseHm(range.split('-')[1]);
    if (!DateTime(day.year, day.month, day.day, end.hour, end.minute).isAfter(now)) continue;
    final isToday = day == DateTime(now.year, now.month, now.day);
    return '${isToday ? 'اليوم' : weekdayName(day)} ${rangeLabel(range)}';
  }
  return 'لا توجد ساعات دوام';
}

/// A doctor's stored hours as a typed map.
Map<String, String> hoursOf(Map<String, dynamic> doctor) => {
      for (final e in (doctor['hours'] as Map? ?? {}).entries) '${e.key}': '${e.value}',
    };

/// The days the doctor works in the next [span] days, starting today.
List<DateTime> workingDays(Map<String, String> hours, DateTime now, {int span = 14}) {
  return [
    for (var i = 0; i < span; i++)
      if (isOrderedRange(hours[dayKey(DateTime(now.year, now.month, now.day + i))] ?? ''))
        DateTime(now.year, now.month, now.day + i),
  ];
}

/// Future start times on [day], every [minutes], that end within the doctor's hours.
List<DateTime> slotsOn(Map<String, String> hours, DateTime day, int minutes, DateTime now) {
  final range = hours[dayKey(day)] ?? '';
  if (minutes <= 0 || !isOrderedRange(range)) return const [];
  final parts = range.split('-');
  final from = parseHm(parts[0]);
  final to = parseHm(parts[1]);
  final end = DateTime(day.year, day.month, day.day, to.hour, to.minute);
  final step = Duration(minutes: minutes);
  final slots = <DateTime>[];
  var start = DateTime(day.year, day.month, day.day, from.hour, from.minute);
  while (!start.add(step).isAfter(end)) {
    if (start.isAfter(now)) slots.add(start);
    start = start.add(step);
  }
  return slots;
}
