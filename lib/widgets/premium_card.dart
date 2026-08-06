import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/app_design.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? borderRadius;
  final Color? borderColor;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: AppDesign.space16, vertical: AppDesign.space8),
      padding: padding ?? const EdgeInsets.all(AppDesign.space16),
      decoration: BoxDecoration(
        color: AppDesign.surface.withOpacity(0.7),
        borderRadius: borderRadius ?? BorderRadius.circular(AppDesign.radius16),
        border: Border.all(
          color: borderColor ?? AppDesign.gold.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: AppDesign.shadowSoft,
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(AppDesign.radius16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: child,
        ),
      ),
    );
  }
}