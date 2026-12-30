import 'package:flutter/material.dart';
import '../core/app_design.dart';

/// Featured hero card styled with a layered Islamic Night & Gold gradient,
/// crisp gold border, and soft ambient glow (no heavy [BackdropFilter]).
class HeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? borderRadius;
  final Color? borderColor;

  const HeroCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedRadius =
        borderRadius ?? BorderRadius.circular(AppDesign.radius24);

    return Container(
      margin: margin ??
          const EdgeInsets.symmetric(
            horizontal: AppDesign.space16,
            vertical: AppDesign.space8,
          ),
      padding: padding ?? const EdgeInsets.all(AppDesign.space24),
      decoration: BoxDecoration(
        gradient: AppDesign.heroGradient,
        borderRadius: resolvedRadius,
        border: Border.all(
          color: borderColor ?? AppDesign.gold.withValues(alpha: 0.32),
          width: 1.1,
        ),
        boxShadow: [
          ...AppDesign.shadowMedium,
          ...AppDesign.shadowGlow,
        ],
      ),
      child: child,
    );
  }
}
