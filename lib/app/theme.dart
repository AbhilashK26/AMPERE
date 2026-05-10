import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF10B77F);
  static const Color background = Color(0xFF0A0A0C);
  static const Color surface = Color(0xFF18181B);
  static const Color surfaceHover = Color(0xFF27272A);
  static const Color muted = Color(0xFF71717A);
  static const Color amber = Color(0xFFF59E0B);
  static const Color sapphire = Color(0xFF3B82F6);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: sapphire,
        tertiary: amber,
        surface: surface,
        surfaceContainerHighest: surfaceHover,
        error: amber,
        onPrimary: Colors.white,
        onSurface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: background,
        selectedItemColor: primary,
        unselectedItemColor: muted,
      ),
      dividerTheme: const DividerThemeData(color: surfaceHover),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: muted),
      ),
    );
  }
}
