import 'package:flutter/material.dart';
import 'app_design.dart';

/// Thin color aliases forwarding to [AppDesign] for backwards compatibility.
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color primaryBg = AppDesign.bgDeep;
  static const Color secondaryBg = AppDesign.surface;
  static const Color tertiaryBg = AppDesign.surfaceLight;

  // Accents
  static const Color primaryAccent = AppDesign.gold;
  static const Color goldAccent = AppDesign.gold;
  static const Color warmWhite = AppDesign.textPrimary;
  static const Color mutedText = AppDesign.textSecondary;

  // Error & highlight states
  static const Color singleMistakeBg = AppDesign.dangerBg;
  static const Color singleMistakeFg = AppDesign.danger;
  static const Color repeatedMistakeBg = AppDesign.repeatedDangerBg;
  static const Color repeatedMistakeFg = AppDesign.repeatedDanger;
  static const Color noteHighlight = AppDesign.goldSoft;
  static const Color noteHighlightFg = AppDesign.gold;

  // Other states
  static const Color success = AppDesign.emerald;
  static const Color disabled = AppDesign.textMuted;

  // Glass effect
  static const Color glassBg = AppDesign.glassBg;
  static const Color glassBorder = AppDesign.glassBorder;
}
