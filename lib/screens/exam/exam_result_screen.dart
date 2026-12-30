import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';

class ExamResultScreen extends ConsumerWidget {
  const ExamResultScreen({super.key});

  String _feedbackMessage(double percentage) {
    if (percentage >= 90) {
      return 'ما شاء الله! فتح الله عليك ورزقك حفظ كتابه والعمل به وبارك فيك';
    }
    if (percentage >= 60) {
      return 'أحسنت! واصل المراجعة لتثبيت الحفظ';
    }
    return 'بارك الله في جهدك! واصل المراجعة لتثبيت الحفظ، فكل تكرار يقربك من الإتقان';
  }

  Color _accentColor(double percentage) {
    if (percentage >= 90) return AppDesign.emerald;
    if (percentage >= 60) return AppDesign.gold;
    return AppDesign.warning;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examState = ref.watch(examProvider);
    final percentage = examState.scorePercentage;
    final accent = _accentColor(percentage);
    final message = _feedbackMessage(percentage);

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'نتيجة الاختبار',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesign.space24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 172,
                height: 172,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 172,
                      height: 172,
                      child: CircularProgressIndicator(
                        value: (percentage / 100).clamp(0.0, 1.0),
                        strokeWidth: 12,
                        backgroundColor: AppDesign.surfaceLight,
                        color: accent,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: AppTypography.numberLarge(color: accent),
                        ),
                        const SizedBox(height: AppDesign.space4),
                        Text(
                          '${examState.correctCount}/${examState.totalAnswered}',
                          style: AppTypography.caption(
                            color: AppDesign.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesign.space28),
              HeroCard(
                margin: EdgeInsets.zero,
                borderColor: accent.withValues(alpha: 0.45),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTypography.arabicTitle(
                    color: accent,
                    fontSize: 19,
                  ),
                ),
              ),
              const SizedBox(height: AppDesign.space16),
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                      label: 'صحيحة',
                      value: '${examState.correctCount}',
                      color: AppDesign.emerald,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statBox(
                      label: 'تحتاج مراجعة',
                      value: '${examState.wrongCount}',
                      color: AppDesign.danger,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statBox(
                      label: 'الإجمالي',
                      value: '${examState.totalAnswered}',
                      color: AppDesign.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesign.space32),
              SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  backgroundColor: AppDesign.gold,
                  onPressed: () {
                    ref.read(examProvider.notifier).reset();
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: Text(
                    'العودة للرئيسية',
                    textAlign: TextAlign.center,
                    style: AppTypography.arabicBody(
                      color: AppDesign.bgDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statBox({
    required String label,
    required String value,
    required Color color,
  }) {
    return PremiumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(
        children: [
          Text(value, style: AppTypography.numberMedium(color: color)),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption(
              color: AppDesign.textSecondary,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
