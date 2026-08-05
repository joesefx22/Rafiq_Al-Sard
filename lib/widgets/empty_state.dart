import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/typography.dart';

class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: AppColors.mutedText.withOpacity(0.6)),
          const SizedBox(height: 20),
          Text(
            message,
            style: AppTypography.arabicBody(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}