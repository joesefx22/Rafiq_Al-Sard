import 'package:flutter/material.dart';

class AppDesign {
  AppDesign._();

  static const Color bgDeep = Color(0xFF050816);
  static const Color surface = Color(0xFF0C1222);
  static const Color surfaceLight = Color(0xFF121B30);

  static const Color gold = Color(0xFFE7C56D);
  static const Color goldDark = Color(0xFFB68E35);

  static const Color softBlue = Color(0xFF69AFFF);

  static const Color danger = Color(0xFFFF5C7A);
  static const Color dangerBg = Color(0x14FF5C7A);
  static const Color repeatedDanger = Color(0xFF8B5CF6);
  static const Color repeatedDangerBg = Color(0x1A8B5CF6);

  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFFB84D);

  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFA0AEC0);

  static const Color glassBg = Color(0x0DFFFFFF);
  static const Color glassBorder = Color(0x1AFFFFFF);

  static List<BoxShadow> shadowSoft = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.5),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> shadowGlow = [
    BoxShadow(
      color: gold.withValues(alpha: 0.3),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space28 = 28;
  static const double space32 = 32;
  static const double space40 = 40;

  static const double radius10 = 10;
  static const double radius12 = 12;
  static const double radius14 = 14;
  static const double radius16 = 16;
  static const double radius20 = 20;
  static const double radius24 = 24;

  static const Duration microDuration = Duration(milliseconds: 120);
  static const Duration fastDuration = Duration(milliseconds: 250);
  static const Duration normalDuration = Duration(milliseconds: 350);
  static const Duration slowDuration = Duration(milliseconds: 500);

  static const Curve easeOut = Curves.easeOutBack;
  static const Curve easeInOut = Curves.easeInOut;
}