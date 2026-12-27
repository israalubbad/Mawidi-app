import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'clinic_auth_page.dart';
import 'clinic_shell.dart';

class ClinicApp extends StatelessWidget {
  const ClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موعدي للعيادات',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const _AuthGate(),
    );
  }
}

// Colors and fonts taken from the prototype's clinic screens.
const _teal = Color(0xFF115E59);
const _ink = Color(0xFF14252E);
const _paper = Color(0xFFF8FAFC);
const _line = Color(0xFFD5E1E4);

ThemeData _theme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _teal,
    primary: _teal,
    onPrimary: Colors.white,
    surface: _paper,
    onSurface: _ink,
    outline: _line,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: _paper,
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.cairo().fontFamily,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Keep the same teal when pressed, focused or disabled.
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: _teal,
        disabledForegroundColor: Colors.white,
        overlayColor: Colors.transparent,
        minimumSize: const Size(0, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _line),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFD9F5F1),
    ),
  );
}

/// Switches between the login page and the clinic shell based on sign-in state.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data == null
            ? const ClinicAuthPage()
            : const ClinicShell();
      },
    );
  }
}
