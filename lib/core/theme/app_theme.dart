import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:summora/core/constants/app_colors.dart';

export 'package:summora/core/constants/app_colors.dart';

TextStyle displayStyle(double size, {Color color = AppColors.pineDark, FontWeight weight = FontWeight.w600, double? height}) {
  return GoogleFonts.fraunces(fontSize: size, color: color, fontWeight: weight, height: height ?? 1.12);
}

TextStyle bodyStyle(double size, {Color color = AppColors.pineDark, FontWeight weight = FontWeight.w400, double? height}) {
  return GoogleFonts.inter(fontSize: size, color: color, fontWeight: weight, height: height ?? 1.4);
}

TextStyle numStyle(double size, {Color color = AppColors.pineDark, FontWeight weight = FontWeight.w700}) {
  return GoogleFonts.inter(
    fontSize: size,
    color: color,
    fontWeight: weight,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.pine,
      primary: AppColors.pine,
      secondary: AppColors.accent,
      surface: AppColors.surface,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.pineDark,
      displayColor: AppColors.pineDark,
      fontFamily: GoogleFonts.inter().fontFamily,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.pineDark,
      scrolledUnderElevation: 0,
    ),
    dividerColor: AppColors.border,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.pineDark,
      contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

BoxDecoration cardDecoration({double radius = 20, Color color = AppColors.surface}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
  );
}
