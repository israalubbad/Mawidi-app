import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/shared/offline_banner.dart';

void main() {
  testWidgets('the offline bar fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: OfflineBar())));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('لا يوجد اتصال'), findsOneWidget);
  });
}
