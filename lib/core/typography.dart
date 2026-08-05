import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTypography {
  // Quran text style
  static TextStyle quranAyah({Color? color}) {
    return TextStyle(
      fontFamily: 'UthmanicHafs',
      fontSize: 28,
      height: 2.0,
      color: color ?? AppColors.warmWhite,
    );
  }

  // UI Arabic
  static TextStyle arabicTitle({Color? color}) {
    return GoogleFonts.tajawal(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: color ?? AppColors.warmWhite,
    );
  }

  static TextStyle arabicBody({Color? color}) {
    return GoogleFonts.tajawal(
      fontSize: 17,
      fontWeight: FontWeight.w400,
      color: color ?? AppColors.warmWhite,
    );
  }

  // Numbers & labels
  static TextStyle numberLarge({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: color ?? AppColors.warmWhite,
    );
  }

  static TextStyle numberMedium({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: color ?? AppColors.warmWhite,
    );
  }

  static TextStyle caption({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: color ?? AppColors.mutedText,
    );
  }
}