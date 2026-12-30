import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/patient/booking/seen_cancellations.dart';
import 'package:mawidi/patient/widgets/cancelled_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Map<String, dynamic> booking(String status, Duration fromNow) => {
        'status': status,
        'doctorName': 'د. محمد أحمد',
        'clinicName': 'مجمع الشفاء الطبي',
        'start': Timestamp.fromDate(DateTime.now().add(fromNow)),
      };
  const day = Duration(days: 1);

  test('only a new cancellation of a future appointment needs a notice', () {
    bool needs(Map<String, dynamic> b, [Set<String> seen = const {}]) =>
        SeenCancellations.needsNotice('b1', b, seen);
    expect(needs(booking('cancelled', day)), isTrue);
    expect(needs(booking('cancelled', day), {'b1'}), isFalse);
    expect(needs(booking('cancelled', -day)), isFalse);
    expect(needs(booking('confirmed', day)), isFalse);
  });

  test('a seen cancellation is remembered, and can be undone', () async {
    SharedPreferences.setMockInitialValues({});
    await SeenCancellations.add('b1');
    SeenCancellations.ids.value = null;
    await SeenCancellations.load();
    expect(SeenCancellations.ids.value, {'b1'});
    await SeenCancellations.remove('b1');
    expect(SeenCancellations.ids.value, isEmpty);
  });

  testWidgets('the card fits a small phone and both buttons work', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final taps = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: CancelledCard(
              data: booking('cancelled', day),
              onClose: () => taps.add('close'),
              onRebook: () => taps.add('rebook'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('حجز موعد آخر'));
    await tester.tap(find.text('حسنًا'));
    expect(taps, ['rebook', 'close']);
  });
}
