import 'package:flutter/material.dart';

/// Supported Mushaf reader color themes.
enum MushafThemeMode {
  parchment('parchment', 'ورقي'),
  night('night', 'ليلي'),
  amoled('amoled', 'أسود حالك');

  final String storageKey;
  final String labelAr;

  const MushafThemeMode(this.storageKey, this.labelAr);

  static MushafThemeMode fromKey(String? key) {
    for (final mode in values) {
      if (mode.storageKey == key) return mode;
    }
    return MushafThemeMode.parchment;
  }

  MushafPalette get palette => AppDesign.mushafPalette(this);
}

/// High-contrast color palette for the Mushaf reader surface.
class MushafPalette {
  final MushafThemeMode mode;
  final Color background;
  final Color frameBackground;
  final Color border;
  final Color ornament;
  final Color ornamentBg;
  final Color text;
  final Color secondaryText;
  final Color verseNumber;
  final Color singleMistakeBg;
  final Color singleMistakeText;
  final Color repeatedMistakeBg;
  final Color repeatedMistakeText;
  final Color noteHighlightBg;
  final Color noteHighlightBorder;

  const MushafPalette({
    required this.mode,
    required this.background,
    required this.frameBackground,
    required this.border,
    required this.ornament,
    required this.ornamentBg,
    required this.text,
    required this.secondaryText,
    required this.verseNumber,
    required this.singleMistakeBg,
    required this.singleMistakeText,
    required this.repeatedMistakeBg,
    required this.repeatedMistakeText,
    required this.noteHighlightBg,
    required this.noteHighlightBorder,
  });
}

class AppDesign {
  AppDesign._();

  // Deep midnight navy backgrounds
  static const Color bgDeep = Color(0xFF060A17);
  static const Color surface = Color(0xFF0E1528);
  static const Color surfaceLight = Color(0xFF162038);
  static const Color surfaceElevated = Color(0xFF1E2B48);

  // Warm royal gold & subtle emerald accent
  static const Color gold = Color(0xFFE6C36A);
  static const Color goldDark = Color(0xFFC49A3A);
  static const Color goldSoft = Color(0x26E6C36A);
  static const Color goldBorder = Color(0x38E6C36A);

  static const Color emerald = Color(0xFF22C58B);
  static const Color emeraldBg = Color(0x1A22C58B);

  static const Color softBlue = Color(0xFF69AFFF);

  // Semantic mistake tokens: soft coral red (single) & royal violet (repeated)
  static const Color danger = Color(0xFFFF6B7A);
  static const Color dangerBg = Color(0x1AFF6B7A);
  static const Color repeatedDanger = Color(0xFF9B6DFF);
  static const Color repeatedDangerBg = Color(0x1F9B6DFF);

  static const Color singleMistake = danger;
  static const Color singleMistakeBg = dangerBg;
  static const Color repeatedMistake = repeatedDanger;
  static const Color repeatedMistakeBg = repeatedDangerBg;

  // Status tokens
  static const Color success = emerald;
  static const Color warning = Color(0xFFF5B74C);

  // Text hierarchy
  static const Color textPrimary = Color(0xFFF7F5EE);
  static const Color textSecondary = Color(0xFF9BA8C2);
  static const Color textMuted = Color(0xFF6B7894);

  // Glass & subtle divider tokens
  static const Color glassBg = Color(0x0DFFFFFF);
  static const Color glassBorder = Color(0x1AFFFFFF);

  // Layered card gradients for 60fps surfaces without BackdropFilter
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      surfaceLight,
      surface,
    ],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0xFF1B2744),
      surface,
      Color(0xFF0A1021),
    ],
  );

  // Mushaf reader palettes
  static const MushafPalette mushafParchment = MushafPalette(
    mode: MushafThemeMode.parchment,
    background: Color(0xFFFBF5E6),
    frameBackground: Color(0xFFF3E8D0),
    border: Color(0xFFC49A3A),
    ornament: Color(0xFFA67C23),
    ornamentBg: Color(0x1FC49A3A),
    text: Color(0xFF1C1610),
    secondaryText: Color(0xFF6B5B45),
    verseNumber: Color(0xFF9A711D),
    singleMistakeBg: Color(0x2EE0485A),
    singleMistakeText: Color(0xFF9E1C2D),
    repeatedMistakeBg: Color(0x2B7C4DFF),
    repeatedMistakeText: Color(0xFF4C1D95),
    noteHighlightBg: Color(0x2EC49A3A),
    noteHighlightBorder: Color(0xFFC49A3A),
  );

  static const MushafPalette mushafNight = MushafPalette(
    mode: MushafThemeMode.night,
    background: Color(0xFF0E1528),
    frameBackground: Color(0xFF060A17),
    border: Color(0x59E6C36A),
    ornament: Color(0xFFE6C36A),
    ornamentBg: Color(0x1AE6C36A),
    text: Color(0xFFF5F0E1),
    secondaryText: Color(0xFF9BA8C2),
    verseNumber: Color(0xFFE6C36A),
    singleMistakeBg: Color(0x33FF6B7A),
    singleMistakeText: Color(0xFFFFA3AD),
    repeatedMistakeBg: Color(0x389B6DFF),
    repeatedMistakeText: Color(0xFFD0B8FF),
    noteHighlightBg: Color(0x29E6C36A),
    noteHighlightBorder: Color(0xFFE6C36A),
  );

  static const MushafPalette mushafAmoled = MushafPalette(
    mode: MushafThemeMode.amoled,
    background: Color(0xFF000000),
    frameBackground: Color(0xFF05070D),
    border: Color(0x4DE6C36A),
    ornament: Color(0xFFD9B45A),
    ornamentBg: Color(0x17E6C36A),
    text: Color(0xFFEDE8DC),
    secondaryText: Color(0xFF8E99AD),
    verseNumber: Color(0xFFD9B45A),
    singleMistakeBg: Color(0x38FF6B7A),
    singleMistakeText: Color(0xFFFF9CA6),
    repeatedMistakeBg: Color(0x3D9B6DFF),
    repeatedMistakeText: Color(0xFFD5BFFF),
    noteHighlightBg: Color(0x2BE6C36A),
    noteHighlightBorder: Color(0xFFD9B45A),
  );

  static MushafPalette mushafPalette(MushafThemeMode mode) {
    switch (mode) {
      case MushafThemeMode.parchment:
        return mushafParchment;
      case MushafThemeMode.night:
        return mushafNight;
      case MushafThemeMode.amoled:
        return mushafAmoled;
    }
  }

  // Elevation shadows
  static List<BoxShadow> shadowSoft = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.32),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.48),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> shadowGlow = [
    BoxShadow(
      color: gold.withValues(alpha: 0.22),
      blurRadius: 24,
      spreadRadius: 1,
    ),
  ];

  // Spacing tokens
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space28 = 28;
  static const double space32 = 32;
  static const double space40 = 40;

  // Radius tokens
  static const double radius10 = 10;
  static const double radius12 = 12;
  static const double radius14 = 14;
  static const double radius16 = 16;
  static const double radius20 = 20;
  static const double radius24 = 24;

  // Animation timings & curves
  static const Duration microDuration = Duration(milliseconds: 120);
  static const Duration fastDuration = Duration(milliseconds: 250);
  static const Duration normalDuration = Duration(milliseconds: 350);
  static const Duration slowDuration = Duration(milliseconds: 500);

  static const Curve easeOut = Curves.easeOutBack;
  static const Curve easeInOut = Curves.easeInOut;
}
