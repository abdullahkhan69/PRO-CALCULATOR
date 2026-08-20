import 'package:flutter/material.dart';

/// Centralized professional dark theme for the calculator app.
class AppTheme {
  AppTheme._();

  static const Color background = Color(0xFF0F0C29);
  static const Color background2 = Color(0xFF24243E);
  static const Color surface = Color(0xFF1B1836);
  static const Color primary = Color(0xFF7F5AF0);
  static const Color secondary = Color(0xFF2CB67D);
  static const Color operatorColor = Color(0xFFFF6B6B);
  static const Color equalsColor = Color(0xFF7F5AF0);
  static const Color numberColor = Color(0xFF2A2D3E);
  static const Color functionColor = Color(0xFF3E4059);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
  );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),
    );
  }
}
