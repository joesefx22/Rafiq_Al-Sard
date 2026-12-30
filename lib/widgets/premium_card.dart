import 'package:flutter/material.dart';
import '../core/app_design.dart';

/// Lightweight 60fps card with layered midnight gradient, subtle border, and
/// soft elevation shadow (no [BackdropFilter] inside scrollable lists).
class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? borderRadius;
  final Color? borderColor;
  final Gradient? gradient;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedRadius =
        borderRadius ?? BorderRadius.circular(AppDesign.radius16);

    return Container(
      margin: margin ??
          const EdgeInsets.symmetric(
            horizontal: AppDesign.space16,
            vertical: AppDesign.space8,
          ),
      padding: padding ?? const EdgeInsets.all(AppDesign.space16),
      decoration: BoxDecoration(
        gradient: gradient ?? AppDesign.cardGradient,
        borderRadius: resolvedRadius,
        border: Border.all(
          color: borderColor ?? AppDesign.gold.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: AppDesign.shadowSoft,
      ),
      child: child,
    );
  }
}
