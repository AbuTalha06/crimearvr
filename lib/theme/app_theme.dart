import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const matteBlack = Color(0xFF0D0D0D);
  static const royalIndigo = Color(0xFF1A237E);
  static const indigoGlow = Color(0xFF536DFE);
  static const successGreen = Color(0xFF00C853);
  static const warningRed = Color(0xFFD32F2F);
  static const cardTop = Color(0xFF111827);
  static const cardBottom = Color(0xFF0D1324);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB0B7C3);
}

class AppTheme {
  static ThemeData get darkTheme {
    final baseText = GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme)
        .apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
      fontFamilyFallback: const ['Noto Sans Devanagari', 'sans-serif'],
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.matteBlack,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.royalIndigo,
        secondary: AppColors.indigoGlow,
        surface: AppColors.cardTop,
        error: AppColors.warningRed,
      ),
      textTheme: baseText,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        color: AppColors.cardTop,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 8,
      ),
    );
  }

  static const LinearGradient pageBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF111324), AppColors.matteBlack],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.cardTop, AppColors.cardBottom],
  );

  static const LinearGradient indigoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.indigoGlow, AppColors.royalIndigo],
  );
}
