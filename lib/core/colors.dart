import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Backgrounds
  static const Color primaryBg = Color(0xFF0B0F14);
  static const Color secondaryBg = Color(0xFF111827);
  static const Color tertiaryBg = Color(0xFF1A2235);

  // Accents
  static const Color primaryAccent = Color(0xFF60A5FA); // لبنى هادئ
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color warmWhite = Color(0xFFF5F5F5);
  static const Color mutedText = Color(0xFFA0AEC0);

  // Error states (subtle, elegant)
  static const Color singleMistakeBg = Color(0x14EF4444); // 8% opacity red
  static const Color singleMistakeFg = Color(0xFFEF4444);
  static const Color repeatedMistakeBg = Color(0x1A8B5CF6); // 10% opacity purple
  static const Color repeatedMistakeFg = Color(0xFF8B5CF6);
  static const Color noteHighlight = Color(0x1AD4AF37); // 10% gold
  static const Color noteHighlightFg = Color(0xFFD4AF37);

  // Other states
  static const Color success = Color(0xFF10B981);
  static const Color disabled = Color(0xFF4B5563);

  // Glass effect
  static const Color glassBg = Color(0xB2111827); // 70% opacity secondaryBg
  static const Color glassBorder = Color(0x0DFFFFFF); // 5% white
}