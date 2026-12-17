import 'package:flutter/material.dart';

/// Design tokens and Material 3 theme matching the LocalFix Figma Make design.
class AppColors {
  AppColors._();

  static const Color tealPrimary = Color(0xFF0F766E);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color tealDark = Color(0xFF115E59);
  static const Color tealDeep = Color(0xFF134E4A);
  static const Color tealSoft = Color(0xFFF0FDFA);
  static const Color tealMint = Color(0xFFCCFBF1);
  static const Color tealBorder = Color(0xFF5EEAD4);
  static const Color tealLightText = Color(0xFFCCFBF1);

  static const Color splashCream = Color(0xFFEFEBDB);
  static const Color background = Color(0xFFF5F9F8);
  static const Color warmCreamCard = Color(0xFFFFFBF2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color coralPrimary = Color(0xFFF97316);
  static const Color indigoSoft = Color(0xFFEEF2FF);
  static const Color indigo700 = Color(0xFF4338CA);

  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);

  static const Color green50 = Color(0xFFF0FDF4);
  static const Color green100 = Color(0xFFDCFCE7);
  static const Color green500 = Color(0xFF22C55E);
  static const Color green600 = Color(0xFF16A34A);
  static const Color green700 = Color(0xFF15803D);

  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color amber600 = Color(0xFFD97706);
  static const Color amber700 = Color(0xFFB45309);
  static const Color amber900 = Color(0xFF78350F);

  static const Color red50 = Color(0xFFFEF2F2);
  static const Color red600 = Color(0xFFDC2626);
  static const Color red700 = Color(0xFFB91C1C);

  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue800 = Color(0xFF1E40AF);

  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose500 = Color(0xFFF43F5E);
  static const Color rose600 = Color(0xFFE11D48);
  static const Color rose700 = Color(0xFFBE123C);

  static const Color cyan50 = Color(0xFFECFEFF);
  static const Color cyan700 = Color(0xFF0E7490);

  static const Color orange50 = Color(0xFFFFF7ED);
  static const Color orange700 = Color(0xFFC2410C);

  static const Color violet50 = Color(0xFFF5F3FF);
  static const Color violet700 = Color(0xFF6D28D9);

  static const Color sky50 = Color(0xFFF0F9FF);
  static const Color sky700 = Color(0xFF0369A1);

  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald700 = Color(0xFF047857);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.tealPrimary,
        primary: AppColors.tealPrimary,
        onPrimary: Colors.white,
        secondary: AppColors.tealDark,
        surface: AppColors.surface,
        onSurface: AppColors.slate900,
        error: AppColors.red600,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Inter',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.slate900,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.slate900,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.slate100,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
