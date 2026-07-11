import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF5B47FB);
  static const Color primaryDark = Color(0xFF3A26D9);
  static const Color primarySoft = Color(0xFFECE8FF);
  static const Color primaryTint = Color(0xFFF6F4FF);

  static const Color success = Color(0xFF2ECC8B);
  static const Color danger = Color(0xFFF14A6B);
  static const Color warning = Color(0xFFFFA940);
  static const Color info = Color(0xFF4C8CFF);

  static const Color accentMint = Color(0xFFCFF5E5);
  static const Color accentMintDeep = Color(0xFF2ECC8B);
  static const Color accentPeach = Color(0xFFFFE3D3);
  static const Color accentPeachDeep = Color(0xFFFF8A5B);
  static const Color accentLavender = Color(0xFFE7DCFF);
  static const Color accentLavenderDeep = Color(0xFF8B65FF);
  static const Color accentSky = Color(0xFFD6E7FF);
  static const Color accentSkyDeep = Color(0xFF4C8CFF);
  static const Color accentSand = Color(0xFFFFF3C4);
  static const Color accentSandDeep = Color(0xFFE9A800);

  static const Color textPrimary = Color(0xFF13111C);
  static const Color textSecondary = Color(0xFF6A6880);
  static const Color textTertiary = Color(0xFFA5A3B8);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF6F5FB);
  static const Color border = Color(0xFFEBE9F5);
  static const Color divider = Color(0xFFF0EEF8);

  static const List<Color> primaryGradient = [
    Color(0xFF6A54FF),
    Color(0xFF4B33E4),
  ];

  static (Color, Color) categoryAccent(String category) {
    switch (category) {
      case 'design':
        return (accentPeach, accentPeachDeep);
      case 'engineering':
        return (accentLavender, accentLavenderDeep);
      case 'marketing':
        return (accentSand, accentSandDeep);
      case 'data':
        return (accentMint, accentMintDeep);
      default:
        return (accentSky, accentSkyDeep);
    }
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData.light(useMaterial3: true);
  final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
    bodyColor: AppColors.textPrimary,
    displayColor: AppColors.textPrimary,
  );

  return base.copyWith(
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.accentLavenderDeep,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: textTheme.copyWith(
      headlineLarge: textTheme.headlineLarge
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
      headlineMedium: textTheme.headlineMedium
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: textTheme.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
      titleLarge:
          textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
      titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(58),
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
      hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textTertiary),
      prefixIconColor: AppColors.textTertiary,
      suffixIconColor: AppColors.textTertiary,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.primarySoft,
      labelStyle: textTheme.labelLarge?.copyWith(color: AppColors.primaryDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
