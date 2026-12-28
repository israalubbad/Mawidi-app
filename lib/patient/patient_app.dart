import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../shared/app_theme.dart';
import 'welcome/start_gate.dart';

/// Root of the patient app. The start gate picks the first page.
class PatientApp extends StatelessWidget {
  const PatientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موعدي',
      debugShowCheckedModeBanner: false,
      theme: mawidiTheme(),
      scrollBehavior: const _DragScroll(),
      // On a wide browser window the app keeps a comfortable phone-like width.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFE8F1F1),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            // Every page starts with a dark teal top, so the status bar icons are white.
            child: AnnotatedRegion(
              value: SystemUiOverlayStyle.light,
              child: Directionality(textDirection: TextDirection.rtl, child: child!),
            ),
          ),
        ),
      ),
      home: const StartGate(),
    );
  }
}

/// Lets a mouse drag the page like a finger, and hides the desktop scrollbar.
class _DragScroll extends MaterialScrollBehavior {
  const _DragScroll();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) => child;
}
