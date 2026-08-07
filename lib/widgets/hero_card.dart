import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/app_design.dart';

class HeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;

  const HeroCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.blur = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: AppDesign.space16, vertical: AppDesign.space8),
      padding: padding ?? const EdgeInsets.all(AppDesign.space24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDesign.radius24),
        border: Border.all(color: AppDesign.gold.withOpacity(0.3), width: 1),
        boxShadow: AppDesign.shadowGlow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDesign.radius24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.05),
                  Colors.white.withValues(alpha: 0.02),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}