import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/patient/booking/slot_math.dart';

void main() {
  // 27 December 2026 is a Sunday.
  final sunday = DateTime(2026, 12, 27);
  const hours = {'sun': '09:00-11:00', 'tue': '10:00-10:50'};

  test('day keys follow the calendar', () {
    expect(dayKey(sunday), 'sun');
    expect(dayKey(DateTime(2026, 12, 28)), 'mon');
    expect(dayKey(DateTime(2027, 1, 2)), 'sat');
  });

  test('working days skip days off', () {
    final days = workingDays(hours, sunday, span: 7);
    expect(days, [sunday, DateTime(2026, 12, 29)]);
  });

  test('slots fill the hours and never run past the end', () {
    final slots = slotsOn(hours, sunday, 30, sunday);
    expect(slots.map((s) => '${s.hour}:${s.minute}'), ['9:0', '9:30', '10:0', '10:30']);
    // 50 minutes only fits one 30-minute visit.
    expect(slotsOn(hours, DateTime(2026, 12, 29), 30, sunday), hasLength(1));
  });

  test('past times today are hidden', () {
    final now = DateTime(2026, 12, 27, 9, 45);
    expect(slotsOn(hours, sunday, 30, now).first, DateTime(2026, 12, 27, 10));
  });

  test('a day off has no slots', () {
    expect(slotsOn(hours, DateTime(2026, 12, 28), 30, sunday), isEmpty);
  });

  test('times read in Arabic', () {
    expect(rangeLabel('09:00-13:30'), '9:00 ص - 1:30 م');
    expect(rangeLabel('bad'), isNull);
  });

  test('next shift is today, or the next working day once today is over', () {
    expect(nextShift(hours, DateTime(2026, 12, 27, 8)), startsWith('اليوم'));
    expect(nextShift(hours, DateTime(2026, 12, 27, 12)), startsWith('الثلاثاء'));
    expect(nextShift(const {}, sunday), 'لا توجد ساعات دوام');
  });
}
