import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Colors and fonts taken from the prototype's screens.
const kTeal = Color(0xFF115E59);
const kInk = Color(0xFF14252E);
const kPaper = Color(0xFFF8FAFC);
const kLine = Color(0xFFD5E1E4);
const kMint = Color(0xFFD9F5F1);

/// The shared look for the clinic website and the patient app.
ThemeData mawidiTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kTeal,
    primary: kTeal,
    onPrimary: Colors.white,
    surface: kPaper,
    onSurface: kInk,
    outline: kLine,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: kPaper,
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
        backgroundColor: kTeal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: kTeal,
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
        borderSide: const BorderSide(color: kLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: kLine),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: kPaper),
    // Side rail (wide screens) and bottom bar (phones): the selected tab
    // keeps its teal look, and pressing does not change the background.
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kMint,
      selectedIconTheme: const IconThemeData(color: kTeal),
      selectedLabelTextStyle: const TextStyle(
        color: kTeal,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kMint,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      iconTheme: const WidgetStatePropertyAll(IconThemeData(color: kTeal)),
    ),
  );
}
