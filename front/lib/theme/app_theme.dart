import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- PREMIUM COLOR PALETTE ---
  static const Color silkBackground = Color(0xFFF9F8F6); // Soft Cream
  static const Color ivorySurface = Color(0xFFFFFFFF);
  static const Color premiumOnyx = Color(0xFF1C1917);    // Deep Stone
  static const Color mutedStone = Color(0xFF78716C);     // Secondary Text
  static const Color borderBeige = Color(0xFFE7E5E4);    // Subtle borders
  static const Color accentGold = Color(0xFFD4AF37);     // Minimal accent

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: premiumOnyx,
        primary: premiumOnyx,
        secondary: mutedStone,
        surface: ivorySurface,
        background: silkBackground,
        outline: borderBeige,
      ),
      scaffoldBackgroundColor: silkBackground,
      
      // --- TYPOGRAPHY ---
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 48,
          fontWeight: FontWeight.w400,
          color: premiumOnyx,
          letterSpacing: -1,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.w500,
          color: premiumOnyx,
        ),
        headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: premiumOnyx,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w300,
          color: premiumOnyx,
          letterSpacing: 0.5,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: premiumOnyx,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w300,
          color: premiumOnyx,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: mutedStone,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: premiumOnyx,
          letterSpacing: 1.2,
        ),
      ),

      // --- WIDGET THEMES ---
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: premiumOnyx, size: 20),
        titleTextStyle: TextStyle(
          color: premiumOnyx,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: 2,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: premiumOnyx,
          foregroundColor: ivorySurface,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2), // Sharp modern look
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.5,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: premiumOnyx,
          side: const BorderSide(color: premiumOnyx, width: 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ivorySurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: borderBeige),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: borderBeige),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: premiumOnyx, width: 1),
        ),
        floatingLabelStyle: const TextStyle(color: premiumOnyx),
      ),

      cardTheme: CardThemeData(
        color: ivorySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderBeige, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 12),
      ),

      dividerTheme: const DividerThemeData(
        thickness: 0.8,
        color: borderBeige,
        space: 32,
      ),
    );
  }
}
