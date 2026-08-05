import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';

class ExamResultScreen extends ConsumerWidget {
  const ExamResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examState = ref.watch(examProvider);
    final percentage = examState.scorePercentage;
    final isPassed = percentage >= 90;

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(title: Text('نتيجة الاختبار', style: AppTypography.arabicTitle())),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 12,
                      backgroundColor: AppColors.tertiaryBg,
                      color: isPassed ? AppColors.goldAccent : AppColors.singleMistakeFg,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${percentage.toStringAsFixed(1)}%',
                            style: AppTypography.numberLarge(color: isPassed ? AppColors.goldAccent : AppColors.singleMistakeFg)),
                        const SizedBox(height: 4),
                        Text('${examState.correctCount}/${examState.totalAnswered}',
                            style: AppTypography.caption()),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              PremiumCard(
                margin: EdgeInsets.zero,
                child: Text(
                  isPassed
                      ? 'فتح الله عليك ورزقك حفظ كتابه والعمل به وبارك في والديك'
                      : 'روح راجع يا تعبان 😄',
                  textAlign: TextAlign.center,
                  style: AppTypography.arabicTitle(color: isPassed ? AppColors.success : AppColors.singleMistakeFg),
                ),
              ),
              const SizedBox(height: 32),
              AnimatedButton(
                backgroundColor: AppColors.primaryAccent,
                onPressed: () {
                  ref.read(examProvider.notifier).reset();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: Text('العودة للرئيسية', style: AppTypography.arabicBody(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}