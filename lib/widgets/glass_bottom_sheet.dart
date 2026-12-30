import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/app_design.dart';

class GlassBottomSheet extends StatelessWidget {
  final Widget child;
  const GlassBottomSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppDesign.surface.withValues(alpha: 0.92),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDesign.radius20),
        ),
        border: Border.all(
          color: AppDesign.gold.withValues(alpha: 0.3),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.54),
            blurRadius: 30,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDesign.radius20),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: child,
          ),
        ),
      ),
    );
  }
}
