import 'package:flutter/material.dart';
import '../core/colors.dart';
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
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Text(
        DurationFormatter.format(duration),
        style: AppTypography.numberMedium(color: AppColors.warmWhite).copyWith(
          fontSize: 18,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}