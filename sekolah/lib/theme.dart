import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkBlue = Color(0xFF0B2340);
  static const Color gold = Color(0xFFD4AF37);
  static const Color scaffoldBackground = Color(0xFFF5F7FA);

  static final ThemeData themeData = ThemeData(
    primaryColor: darkBlue,
    colorScheme: ColorScheme.fromSeed(
      seedColor: darkBlue,
      primary: darkBlue,
      secondary: gold,
    ),
    scaffoldBackgroundColor: scaffoldBackground,
    fontFamily: 'Poppins',
    appBarTheme: const AppBarTheme(
      backgroundColor: darkBlue,
      foregroundColor: Colors.white,
      elevation: 2,
      titleTextStyle: TextStyle(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
      toolbarTextStyle: TextStyle(color: Colors.white),
      iconTheme: IconThemeData(color: Colors.white),
      actionsIconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: darkBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}
