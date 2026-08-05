import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/typography.dart';
import 'premium_card.dart';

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
    Color numberColor = AppColors.goldAccent;

    if (mistakeCount == 1) {
      bgColor = AppColors.singleMistakeBg;
      borderColor = AppColors.singleMistakeFg.withOpacity(0.3);
      numberColor = AppColors.singleMistakeFg;
    } else if (mistakeCount >= 2) {
      bgColor = AppColors.repeatedMistakeBg;
      borderColor = AppColors.repeatedMistakeFg.withOpacity(0.4);
      numberColor = AppColors.repeatedMistakeFg;
    }

    if (hasNote && mistakeCount == 0) {
      bgColor = AppColors.noteHighlight;
      borderColor = AppColors.noteHighlightFg.withOpacity(0.3);
      numberColor = AppColors.noteHighlightFg;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: PremiumCard(
          padding: const EdgeInsets.all(12),
          borderRadius: BorderRadius.circular(14),
          borderColor: borderColor,
          // إذا كان للبطاقة لون خلفية، نستبدل الشفاف بـ GlassBg المدمج
          child: Stack(
            children: [
              if (bgColor != Colors.transparent)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // رقم الآية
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
                  // النص القرآني
                  Expanded(
                    child: Text(
                      text,
                      textAlign: TextAlign.right,
                      style: AppTypography.quranAyah(color: AppColors.warmWhite),
                    ),
                  ),
                  // مؤشر الأخطاء
                  if (mistakeCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: mistakeCount == 1
                              ? AppColors.singleMistakeBg
                              : AppColors.repeatedMistakeBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: mistakeCount == 1
                                ? AppColors.singleMistakeFg.withOpacity(0.5)
                                : AppColors.repeatedMistakeFg.withOpacity(0.5),
                          ),
                        ),
                        child: Text(
                          '$mistakeCount',
                          style: AppTypography.caption(
                            color: mistakeCount == 1
                                ? AppColors.singleMistakeFg
                                : AppColors.repeatedMistakeFg,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}