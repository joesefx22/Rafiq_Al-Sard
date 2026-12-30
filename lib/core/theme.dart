import 'package:flutter/material.dart';
import 'app_design.dart';
import 'typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppDesign.gold,
      onPrimary: AppDesign.bgDeep,
      primaryContainer: AppDesign.goldDark,
      onPrimaryContainer: AppDesign.textPrimary,
      secondary: AppDesign.emerald,
      onSecondary: AppDesign.bgDeep,
      secondaryContainer: AppDesign.emeraldBg,
      onSecondaryContainer: AppDesign.emerald,
      tertiary: AppDesign.softBlue,
      onTertiary: AppDesign.bgDeep,
      surface: AppDesign.surface,
      onSurface: AppDesign.textPrimary,
      surfaceContainerHighest: AppDesign.surfaceLight,
      onSurfaceVariant: AppDesign.textSecondary,
      error: AppDesign.danger,
      onError: Colors.white,
      outline: AppDesign.glassBorder,
    );

    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDesign.radius12),
      borderSide: const BorderSide(color: AppDesign.glassBorder),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppDesign.bgDeep,
      primaryColor: AppDesign.gold,
      canvasColor: AppDesign.surface,
      cardColor: AppDesign.surface,
      dividerColor: AppDesign.glassBorder,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppDesign.textPrimary,
        iconTheme: const IconThemeData(color: AppDesign.gold),
        titleTextStyle: AppTypography.arabicTitle(color: AppDesign.gold),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppDesign.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesign.radius20),
          side: BorderSide(color: AppDesign.gold.withValues(alpha: 0.25)),
        ),
        titleTextStyle: AppTypography.arabicTitle(color: AppDesign.gold),
        contentTextStyle: AppTypography.arabicBody(color: AppDesign.textPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppDesign.surfaceLight,
        contentTextStyle: AppTypography.arabicBody(color: AppDesign.textPrimary),
        actionTextColor: AppDesign.gold,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesign.radius12),
          side: BorderSide(color: AppDesign.gold.withValues(alpha: 0.25)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppDesign.surfaceLight,
        hintStyle: AppTypography.caption(color: AppDesign.textSecondary),
        labelStyle: AppTypography.arabicBody(color: AppDesign.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDesign.space16,
          vertical: AppDesign.space12,
        ),
        border: baseBorder,
        enabledBorder: baseBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radius12),
          borderSide: const BorderSide(color: AppDesign.gold, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radius12),
          borderSide: const BorderSide(color: AppDesign.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesign.radius12),
          borderSide: const BorderSide(color: AppDesign.danger, width: 1.4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppDesign.gold,
        inactiveTrackColor: AppDesign.surfaceLight,
        thumbColor: AppDesign.gold,
        overlayColor: AppDesign.gold.withValues(alpha: 0.2),
        valueIndicatorColor: AppDesign.surfaceElevated,
        valueIndicatorTextStyle: AppTypography.caption(color: AppDesign.gold),
        trackHeight: 4,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppDesign.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDesign.radius20),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppDesign.glassBorder,
        thickness: 1,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.numberLarge(),
        headlineSmall: AppTypography.arabicTitle(),
        titleLarge: AppTypography.arabicTitle(),
        titleMedium: AppTypography.arabicSubtitle(),
        bodyLarge: AppTypography.arabicBody(),
        bodyMedium: AppTypography.caption(),
        labelLarge: AppTypography.arabicBody(fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppDesign.gold,
          foregroundColor: AppDesign.bgDeep,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDesign.space24,
            vertical: 14,
          ),
          textStyle: AppTypography.arabicBody(
            color: AppDesign.bgDeep,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDesign.radius12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppDesign.gold,
          textStyle: AppTypography.arabicBody(color: AppDesign.gold),
        ),
      ),
    );
  }
}
