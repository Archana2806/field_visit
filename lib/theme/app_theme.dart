import 'package:flutter/material.dart';

class AppTheme {
  static const slate = Color(0xFF202A39);
  static const blue = Color(0xFF52769D);
  static const background = Color(0xFFE9EDF2);
  static const muted = Color(0xFF697586);
  static const green = Color(0xFF2E7D5A);
  static const amber = Color(0xFF946200);
  static const red = Color(0xFFB64141);

  static final light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: blue, surface: Colors.white),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(backgroundColor: background, foregroundColor: slate, elevation: 0),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE0E5EB))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: blue, width: 1.5)),
    ),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
  );
}
