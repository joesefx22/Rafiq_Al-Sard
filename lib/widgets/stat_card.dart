import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/typography.dart';
import 'premium_card.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(14),
      margin: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: valueColor ?? AppColors.primaryAccent),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTypography.numberMedium(
              color: valueColor ?? AppColors.warmWhite,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.caption(),
          ),
        ],
      ),
    );
  }
}