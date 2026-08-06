import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../utils/duration_formatter.dart';

class TimerWidget extends StatelessWidget {
  final Duration duration;
  const TimerWidget({super.key, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppDesign.surface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppDesign.gold.withOpacity(0.4)),
      ),
      child: Text(
        DurationFormatter.format(duration),
        style: AppTypography.numberMedium(color: AppDesign.gold).copyWith(
          fontSize: 18,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}