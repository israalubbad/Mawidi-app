/// Two-digit number, for example 9 becomes "09".
String _two(int n) => n.toString().padLeft(2, '0');

/// Time as HH:MM, for example 09:30.
String timeText(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// Date as DD/MM/YYYY, for example 27/12/2026.
String dateText(DateTime t) => '${_two(t.day)}/${_two(t.month)}/${t.year}';

/// True when both dates fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
