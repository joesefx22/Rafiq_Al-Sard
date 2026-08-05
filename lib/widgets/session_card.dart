import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/typography.dart';
import '../models/session.dart';
import '../utils/duration_formatter.dart';
import 'premium_card.dart';

class SessionCard extends StatelessWidget {
  final Session session;
  final VoidCallback onTap;

  const SessionCard({
    super.key,
    required this.session,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: PremiumCard(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(14),
        borderColor: AppColors.primaryAccent.withOpacity(0.3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'جلسة ${session.id}',
              style: AppTypography.arabicTitle(
                color: AppColors.primaryAccent,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${session.mistakesCount} أخطاء',
                  style: AppTypography.caption(
                    color: AppColors.singleMistakeFg,
                  ),
                ),
                Text(
                  'صفحة ${session.startPage} → ${session.endPage}',
                  style: AppTypography.caption(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              DurationFormatter.format(Duration(seconds: session.durationSeconds)),
              style: AppTypography.caption(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}