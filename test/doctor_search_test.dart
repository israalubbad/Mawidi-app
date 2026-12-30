import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/patient/widgets/catalog.dart';
import 'package:mawidi/patient/widgets/doctor_card.dart';
import 'package:mawidi/patient/widgets/doctor_details_card.dart';
import 'package:mawidi/patient/widgets/doctor_search.dart';
import 'package:mawidi/shared/fee.dart';

const _clinic = {'name': 'عيادة الاختبار', 'area': 'غزة', 'address': 'الرمال'};
const _doctor = {
  'name': 'د. خالد',
  'clinicId': 'open',
  'departmentId': 'teeth',
  'price': 50,
  'slotMinutes': 30,
};

void main() {
  const catalog = Catalog(
    clinics: {'open': _clinic},
    doctors: {
      'a': _doctor,
      'b': {'name': 'د. سارة', 'clinicId': 'open', 'departmentId': 'heart'},
      'hidden': {'name': 'د. خالد', 'clinicId': 'pending', 'departmentId': 'teeth'},
    },
    departments: {'teeth': 'الأسنان', 'heart': 'القلب'},
  );

  test('doctors are found by name, clinic, or department, only in approved clinics', () {
    expect(matchingDoctors(catalog), ['a', 'b']);
    expect(matchingDoctors(catalog, query: 'خالد'), ['a']);
    expect(matchingDoctors(catalog, query: 'الاختبار'), ['a', 'b']);
    expect(matchingDoctors(catalog, query: 'القلب'), ['b']);
    expect(matchingDoctors(catalog, departmentId: 'teeth'), ['a']);
    expect(matchingDoctors(catalog, query: 'سارة', departmentId: 'teeth'), isEmpty);
  });

  test('choosing an area keeps only its clinics and their doctors', () {
    expect(matchingDoctors(catalog.inArea('غزة')), ['a', 'b']);
    expect(matchingDoctors(catalog.inArea('رفح')), isEmpty);
    expect(catalog.inArea(null).clinics, catalog.clinics);
  });

  test('a doctor may leave the fee unset', () {
    expect(feeText(50), '50 شيكل');
    expect(feeText(0), 'غير محدد');
    expect(feeText(null), 'غير محدد');
  });

  testWidgets('both cards fit a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Column(
              children: [
                DoctorCard(
                  doctorId: 'a',
                  data: _doctor,
                  clinic: _clinic,
                  department: 'الأسنان',
                  showClinic: true,
                ),
                DoctorDetailsCard(
                  doctorId: 'a',
                  data: _doctor,
                  clinic: _clinic,
                  department: 'الأسنان',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('احجز'), findsOneWidget);
    expect(find.text('عرض المواعيد'), findsOneWidget);
    expect(find.text('50 شيكل'), findsOneWidget);
  });
}
