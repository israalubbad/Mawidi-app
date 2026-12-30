import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/patient/area/area_button.dart';
import 'package:mawidi/patient/area/patient_area.dart';
import 'package:mawidi/patient/widgets/patient_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the patient picks an area and it is remembered', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: PatientTopBar(title: 'العيادات والأطباء', action: AreaButton()),
          ),
        ),
      ),
    );
    await tester.tap(find.text('كل المناطق'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خان يونس'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('خان يونس'), findsOneWidget);

    PatientArea.current.value = null;
    await PatientArea.load();
    expect(PatientArea.current.value, 'خان يونس');
  });
}
