import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';

class AyahCardV2 extends StatelessWidget {
  final int ayahNumber;
  final String text;
  final int mistakeCount;
  final bool hasNote;
  final VoidCallback onTap;

  const AyahCardV2({
    super.key,
    required this.ayahNumber,
    required this.text,
    required this.mistakeCount,
    this.hasNote = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.transparent;
    Color? borderColor;
    Color numberColor = AppDesign.gold;

    if (mistakeCount == 1) {
      bgColor = AppDesign.dangerBg;
      borderColor = AppDesign.danger;
      numberColor = AppDesign.danger;
    } else if (mistakeCount >= 2) {
      bgColor = AppDesign.repeatedDangerBg;
      borderColor = AppDesign.repeatedDanger;
      numberColor = AppDesign.repeatedDanger;
    }

    if (hasNote && mistakeCount == 0) {
      bgColor = AppDesign.gold.withOpacity(0.2);
      borderColor = AppDesign.gold;
      numberColor = AppDesign.gold;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor != Colors.transparent ? bgColor : AppDesign.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor ?? AppDesign.gold.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: AppDesign.shadowSoft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: numberColor.withOpacity(0.15),
                border: Border.all(color: numberColor, width: 1.8),
              ),
              alignment: Alignment.center,
              child: Text(
                '$ayahNumber',
                style: AppTypography.numberMedium(color: numberColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.right,
                style: AppTypography.quranAyah(color: AppDesign.textPrimary),
              ),
            ),
            if (mistakeCount > 0)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: mistakeCount == 1 ? AppDesign.dangerBg : AppDesign.repeatedDangerBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: mistakeCount == 1 ? AppDesign.danger : AppDesign.repeatedDanger),
                  ),
                  child: Text(
                    '$mistakeCount',
                    style: AppTypography.caption(
                      color: mistakeCount == 1 ? AppDesign.danger : AppDesign.repeatedDanger,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}