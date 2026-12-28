import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/patient/welcome/first_launch.dart';
import 'package:mawidi/patient/welcome/intro_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> open(WidgetTester tester, VoidCallback onDone) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: IntroPage(onDone: onDone),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the button walks through the three screens, then finishes', (tester) async {
    var done = 0;
    await open(tester, () => done++);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    expect(done, 0);
    await tester.tap(find.text('ابدأ الآن'));
    expect(done, 1);
  });

  testWidgets('skip finishes from the first screen', (tester) async {
    var done = 0;
    await open(tester, () => done++);
    await tester.tap(find.text('تخطي'));
    expect(done, 1);
  });

  test('the intro is remembered after it was shown', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await FirstLaunch.introSeen(), isFalse);
    await FirstLaunch.markIntroSeen();
    expect(await FirstLaunch.introSeen(), isTrue);
  });
}
