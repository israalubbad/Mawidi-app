import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mawidi/clinic/clinic_shell.dart';

// Builds the shell without Firebase, so only the layout is checked.
Widget _app() => const MaterialApp(
  builder: _rtl,
  home: ClinicShell(),
);

Widget _rtl(BuildContext context, Widget? child) =>
    Directionality(textDirection: TextDirection.rtl, child: child!);

void main() {
  testWidgets('wide screen shows the side rail and no bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('phone shows the bottom bar and the drawer', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(DrawerButton), findsOneWidget);
  });

  testWidgets('tapping a bottom item opens that section', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('الأطباء'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الأطباء'), findsWidgets);
    expect(find.byType(AppBar), findsOneWidget);
  });
}
