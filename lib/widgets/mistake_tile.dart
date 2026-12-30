import 'package:flutter/material.dart';

import '../core/app_design.dart';
import '../core/typography.dart';
import '../models/mistake.dart';
import '../utils/quran_helpers.dart';
import 'premium_card.dart';

class MistakeTile extends StatelessWidget {
  final MistakeWithAyah mistake;
  final VoidCallback onTap;

  const MistakeTile({
    super.key,
    required this.mistake,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRepeated = mistake.totalErrors >= 2;
    final accentColor = isRepeated ? AppDesign.repeatedDanger : AppDesign.danger;
    final badgeBg = isRepeated ? AppDesign.repeatedDangerBg : AppDesign.dangerBg;
    final cleanedAyah = QuranHelpers.cleanAyahText(mistake.ayaText);
    final surahLabel = mistake.soraName.isNotEmpty
        ? '${mistake.soraName} • آية ${mistake.ayaNo}'
        : 'آية ${mistake.ayaNo}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDesign.radius16),
        child: PremiumCard(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.all(14),
          borderRadius: BorderRadius.circular(AppDesign.radius16),
          borderColor: accentColor.withValues(alpha: 0.42),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppDesign.goldSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppDesign.gold.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            surahLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(
                              color: AppDesign.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppDesign.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppDesign.glassBorder),
                          ),
                          child: Text(
                            'ص ${mistake.page}',
                            style: AppTypography.caption(
                              color: AppDesign.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isRepeated
                              ? Icons.priority_high_rounded
                              : Icons.error_outline_rounded,
                          size: 13,
                          color: accentColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${mistake.totalErrors}',
                          style: AppTypography.numberMedium(
                            color: accentColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (cleanedAyah.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  cleanedAyah,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.quranAyah(
                    color: AppDesign.textPrimary,
                    fontSize: 19,
                    height: 1.75,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (mistake.recitationCount > 0)
                          _breakdownChip(
                            label: 'تسميع: ${mistake.recitationCount}',
                            color: AppDesign.gold,
                          ),
                        if (mistake.examCount > 0)
                          _breakdownChip(
                            label: 'اختبار: ${mistake.examCount}',
                            color: AppDesign.danger,
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: AppDesign.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _breakdownChip({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: AppTypography.caption(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
