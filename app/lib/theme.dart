import 'package:flutter/material.dart';

ThemeData buildTheme() {
  const primary = Color(0xFF00E5B4);
  const bg = Color(0xFF0A0F14);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      surface: Color(0xFF111820),
    ),
    textTheme: const TextTheme(
      headlineMedium:
          TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
      bodyLarge: TextStyle(color: Colors.white70, height: 1.4),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
