import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryTeal = Color(0xFF00897B); // Classic teal
  static const Color accentCoral = Color(0xFFFF7043);
  static const Color accentSkyBlue = Color(0xFF42A5F5);
  
  // "Not too dark, not too light" - Soft Slate Theme
  static const Color backgroundLight = Color(0xFFF0F4F8); // Very soft cool grey background
  static const Color surface = Color(0xFFFFFFFF); // Pure white for cards/text fields to stand out
  static const Color textDark = Color(0xFF1E293B); // Slate dark blue/grey for text
  static const Color textLight = Color(0xFF64748B); // Soft slate grey

  static Color heartRateZone(double bpm) {
    if (bpm < 60) return accentSkyBlue;       
    if (bpm < 100) return primaryTeal;         
    if (bpm < 140) return const Color(0xFFFFCA28); 
    return accentCoral;                         
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: primaryTeal,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: const ColorScheme.light(
        primary: primaryTeal,
        secondary: accentCoral,
        tertiary: accentSkyBlue,
        surface: surface,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        displayLarge: GoogleFonts.poppins(color: textDark, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.poppins(color: textDark, fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.poppins(color: textDark),
        bodyMedium: GoogleFonts.poppins(color: textLight),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: primaryTeal,
        unselectedItemColor: textLight,
        backgroundColor: surface,
        elevation: 8,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundLight,
        elevation: 0,
        iconTheme: const IconThemeData(color: textDark),
        titleTextStyle: GoogleFonts.poppins(
          color: textDark, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      useMaterial3: true,
    );
  }
}
