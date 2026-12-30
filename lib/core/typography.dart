import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_design.dart';

const List<String> _arabicIndicDigits = [
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

/// Converts Western digits in [number] into Arabic-Indic numerals (`٠١٢٣٤٥٦٧٨٩`)
/// for Quran verse end markers and Arabic UI counters.
String toArabicDigits(int number) => AppTypography.toArabicDigits(number);

class AppTypography {
  AppTypography._();

  /// Converts Western digits in [number] into Arabic-Indic numerals (`٠١٢٣٤٥٦٧٨٩`).
  static String toArabicDigits(int number) {
    final raw = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final code = raw.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(_arabicIndicDigits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  /// Quran text style using Google Fonts Amiri Quran.
  static TextStyle quranAyah({
    Color? color,
    double fontSize = 24,
    double height = 2.15,
  }) {
    return GoogleFonts.amiriQuran(
      fontSize: fontSize,
      height: height,
      color: color ?? AppDesign.textPrimary,
    );
  }

  /// Arabic UI title style using Tajawal.
  static TextStyle arabicTitle({
    Color? color,
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return GoogleFonts.tajawal(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppDesign.textPrimary,
    );
  }

  /// Arabic UI subtitle style using Tajawal.
  static TextStyle arabicSubtitle({
    Color? color,
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.tajawal(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppDesign.textPrimary,
    );
  }

  /// Arabic UI body style using Tajawal.
  static TextStyle arabicBody({
    Color? color,
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return GoogleFonts.tajawal(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppDesign.textPrimary,
    );
  }

  /// Arabic UI caption style using Tajawal.
  static TextStyle caption({
    Color? color,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.tajawal(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppDesign.textSecondary,
    );
  }

  /// Large numeric stats style using IBM Plex Sans Arabic.
  static TextStyle numberLarge({
    Color? color,
    double fontSize = 34,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return GoogleFonts.ibmPlexSansArabic(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppDesign.textPrimary,
    );
  }

  /// Medium numeric stats style using IBM Plex Sans Arabic.
  static TextStyle numberMedium({
    Color? color,
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.ibmPlexSansArabic(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppDesign.textPrimary,
    );
  }
}
