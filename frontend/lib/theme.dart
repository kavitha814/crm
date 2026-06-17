import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF1E40AF); // Premium dark blue
  static const Color primaryLight = Color(0xFF3B82F6); // Elegant accent blue
  static const Color background = Color(0xFFF8FAFC); // Very light slate gray/blue
  static const Color cardBg = Colors.white;
  
  // Status Colors (Soft and Harmonious)
  static const Color paid = Color(0xFF10B981); // Emerald Green
  static const Color paidBg = Color(0xFFECFDF5);
  
  static const Color partial = Color(0xFFF59E0B); // Amber Yellow
  static const Color partialBg = Color(0xFFFEF3C7);
  
  static const Color pending = Color(0xFFEF4444); // Soft Rose Red
  static const Color pendingBg = Color(0xFFFEE2E2);
  
  static const Color textDark = Color(0xFF0F172A); // Dark slate for titles
  static const Color textMuted = Color(0xFF64748B); // Secondary gray
  
  static const Color border = Color(0xFFE2E8F0); // Subtle slate borders
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        background: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.outfit(
          color: AppColors.textDark,
          fontWeight: FontWeight.bold,
          fontSize: 28,
        ),
        headlineMedium: GoogleFonts.outfit(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
          fontSize: 22,
        ),
        titleLarge: GoogleFonts.outfit(
          color: AppColors.textDark,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        bodyLarge: GoogleFonts.inter(
          color: AppColors.textDark,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.inter(
          color: AppColors.textMuted,
          fontSize: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
        ),
        labelStyle: GoogleFonts.inter(color: AppColors.textMuted),
        hintStyle: GoogleFonts.inter(color: AppColors.textMuted.withOpacity(0.6)),
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: AppColors.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButtonStyleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// Inline helper because we cannot use standard extensions easily without imports
ButtonStyle ElevatedButtonStyleFrom({
  required Color backgroundColor,
  required Color foregroundColor,
  required double elevation,
  required EdgeInsetsGeometry padding,
  required OutlinedBorder shape,
  required TextStyle textStyle,
}) {
  return ButtonStyle(
    backgroundColor: MaterialStateProperty.all<Color>(backgroundColor),
    foregroundColor: MaterialStateProperty.all<Color>(foregroundColor),
    elevation: MaterialStateProperty.all<double>(elevation),
    padding: MaterialStateProperty.all<EdgeInsetsGeometry>(padding),
    shape: MaterialStateProperty.all<OutlinedBorder>(shape),
    textStyle: MaterialStateProperty.all<TextStyle>(textStyle),
  );
}
