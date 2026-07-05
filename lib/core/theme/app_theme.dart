import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Premium Dark Color Palette based on User's choice:
  // #112E81 (Deep Navy), #4647AE (Royal Purple-Indigo), #4382DF (Vibrant Blue), #AACCD6 (Ice Blue)
  
  static const Color background = Color(0xFF090D1A); // Deep dark space background
  static const Color cardBg = Color(0xFF131C38); // Dark card blending #112E81 with background
  static const Color primaryDark = Colors.white; // Text is light
  
  static const Color colorDeepBlue = Color(0xFF112E81); 
  static const Color colorIndigo = Color(0xFF4647AE);
  static const Color colorVibrantBlue = Color(0xFF4382DF);
  static const Color colorIceBlue = Color(0xFFAACCD6);

  static const Color accentGreen = Color(0xFF00F2FE); // Accent for income / success progress
  static const Color accentRed = Color(0xFFFF5252); // Accent for expense / danger progress

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      primaryColor: colorVibrantBlue,
      cardColor: cardBg,
      colorScheme: const ColorScheme.dark(
        primary: colorVibrantBlue,
        onPrimary: Colors.white,
        secondary: colorIndigo,
        onSecondary: Colors.white,
        surface: cardBg,
        onSurface: Colors.white,
        background: background,
        onBackground: Colors.white,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorVibrantBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: colorVibrantBlue,
        foregroundColor: Colors.white,
        elevation: 6,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardBg,
        labelStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}
