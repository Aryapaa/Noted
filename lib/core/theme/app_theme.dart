import 'package:flutter/material.dart';

class AppTheme {
  static ColorScheme lightScheme() => ColorScheme.fromSeed(
        seedColor: Colors.blueGrey,
        brightness: Brightness.light,
      );

  static ColorScheme darkScheme() => ColorScheme.fromSeed(
        seedColor: Colors.blueGrey,
        brightness: Brightness.dark,
      );

  static ThemeData light() {
    final cs = lightScheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation: 1,
      ),
      floatingActionButtonTheme:
          FloatingActionButtonThemeData(backgroundColor: cs.primary),
    );
  }

  static ThemeData dark() {
    final cs = darkScheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      appBarTheme: AppBarTheme(
        backgroundColor: cs.background,
        foregroundColor: cs.onBackground,
        elevation: 1,
      ),
      floatingActionButtonTheme:
          FloatingActionButtonThemeData(backgroundColor: cs.secondary),
    );
  }
}
