import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFF00685f);
  static const primaryContainer = Color(0xFF89f5e7);
  static const onPrimary = Color(0xFFffffff);

  static const secondary = Color(0xFF006780);
  static const secondaryContainer = Color(0xFF76dcff);
  static const onSecondary = Color(0xFFffffff);

  static const tertiary = Color(0xFF924628);
  static const tertiaryContainer = Color(0xFFffdbce);

  static const error = Color(0xFFba1a1a);
  static const errorContainer = Color(0xFFffdad6);

  static const background = Color(0xFFf5faf8);
  static const surface = Color(0xFFffffff);
  static const surfaceContainerLow = Color(0xFFf0f5f2);
  static const surfaceContainer = Color(0xFFeaefed);
  static const onSurface = Color(0xFF171d1c);
  static const onSurfaceVariant = Color(0xFF3d4947);
  static const outline = Color(0xFF6d7a77);
  static const outlineVariant = Color(0xFFbcc9c6);

  static const statusHealthy = Color(0xFF00685f);
  static const statusCaution = Color(0xFFb06000);
  static const statusDanger = Color(0xFFba1a1a);

  static BoxShadow get cardShadow => const BoxShadow(
        color: Color(0x0D0D9484),
        blurRadius: 20,
        offset: Offset(0, 4),
      );
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double containerPadding = 20;
  static const double gutter = 16;
}

class AppRadius {
  AppRadius._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 24;
}

class AppTextStyles {
  AppTextStyles._();

  static TextStyle display = GoogleFonts.plusJakartaSans(
    fontSize: 32, fontWeight: FontWeight.w700, height: 1.2,
    color: AppColors.onSurface,
  );
  static TextStyle h1 = GoogleFonts.plusJakartaSans(
    fontSize: 24, fontWeight: FontWeight.w700, height: 1.3,
    color: AppColors.onSurface,
  );
  static TextStyle h2 = GoogleFonts.plusJakartaSans(
    fontSize: 20, fontWeight: FontWeight.w600, height: 1.4,
    color: AppColors.onSurface,
  );
  static TextStyle bodyLarge = GoogleFonts.plusJakartaSans(
    fontSize: 16, fontWeight: FontWeight.w400, height: 1.6,
    color: AppColors.onSurface,
  );
  static TextStyle bodyMedium = GoogleFonts.plusJakartaSans(
    fontSize: 14, fontWeight: FontWeight.w400, height: 1.5,
    color: AppColors.onSurface,
  );
  static TextStyle labelMedium = GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500, height: 1.4,
    letterSpacing: 0.02 * 12,
    color: AppColors.onSurfaceVariant,
  );
  static TextStyle labelSmall = GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w600, height: 1.2,
    letterSpacing: 0.05 * 11,
    color: AppColors.onSurfaceVariant,
  );
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.secondary,
          onSecondary: AppColors.onSecondary,
          error: AppColors.error,
          onError: AppColors.onPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.onSurface,
        ),
        textTheme: TextTheme(
          displayLarge: AppTextStyles.display,
          headlineLarge: AppTextStyles.h1,
          headlineMedium: AppTextStyles.h2,
          bodyLarge: AppTextStyles.bodyLarge,
          bodyMedium: AppTextStyles.bodyMedium,
          labelMedium: AppTextStyles.labelMedium,
          labelSmall: AppTextStyles.labelSmall,
        ),
      );
}
