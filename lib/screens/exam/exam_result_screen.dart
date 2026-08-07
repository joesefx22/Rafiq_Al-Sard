import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/animated_button.dart'; // تم استبدال subtle_button

class ExamResultScreen extends ConsumerWidget {
  const ExamResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examState = ref.watch(examProvider);
    final percentage = examState.scorePercentage;
    final isPassed = percentage >= 90;

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('نتيجة الاختبار', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDesign.space24),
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
                      backgroundColor: AppDesign.surface,
                      color: isPassed ? AppDesign.gold : AppDesign.danger,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${percentage.toStringAsFixed(1)}%',
                            style: AppTypography.numberLarge(
                                color: isPassed ? AppDesign.gold : AppDesign.danger)),
                        const SizedBox(height: AppDesign.space4),
                        Text('${examState.correctCount}/${examState.totalAnswered}',
                            style: AppTypography.caption(color: AppDesign.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesign.space32),
              HeroCard(
                child: Text(
                  isPassed
                      ? 'فتح الله عليك ورزقك حفظ كتابه والعمل به وبارك في والديك'
                      : 'روح راجع يا تعبان 😄',
                  textAlign: TextAlign.center,
                  style: AppTypography.arabicTitle(
                      color: isPassed ? AppDesign.success : AppDesign.danger),
                ),
              ),
              const SizedBox(height: AppDesign.space32),
              AnimatedButton(
                backgroundColor: AppDesign.gold,
                onPressed: () {
                  ref.read(examProvider.notifier).reset();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: Text('العودة للرئيسية', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}