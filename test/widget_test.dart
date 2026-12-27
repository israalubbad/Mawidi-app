import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mawidi/shared/app_shell.dart';
import 'package:mawidi/shared/side_rail.dart';

// Builds the shared shell without Firebase, so only the layout is checked.
Widget _app() => MaterialApp(
  builder: _rtl,
  home: AppShell(
    destinations: const [
      ShellDestination('الرئيسية', Icons.dashboard_outlined),
      ShellDestination('الأقسام', Icons.apartment_outlined),
      ShellDestination('الأطباء', Icons.medical_services_outlined),
    ],
    pages: const [
      Center(child: Text('page one')),
      Center(child: Text('page two')),
      Center(child: Text('page three')),
    ],
    onSignOut: () {},
  ),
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

    expect(find.byType(SideRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('phone shows the bottom bar and the drawer', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_app());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(SideRail), findsNothing);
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

    expect(find.text('page three'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });
}
