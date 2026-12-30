import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/premium_card.dart';
import 'mutashabih_exam_screen.dart';

class MutashabihResultScreen extends ConsumerWidget {
  const MutashabihResultScreen({super.key});

  String _feedbackMessage(double percentage) {
    if (percentage >= 90) {
      return 'ما شاء الله! فتح الله عليك ورزقك حفظ كتابه والعمل به';
    }
    if (percentage >= 60) {
      return 'أحسنت! واصل المراجعة لتثبيت الحفظ';
    }
    return 'أحسنت! واصل المراجعة لتثبيت الحفظ، فالتكرار يرسّخ المتشابهات';
  }

  Color _accentColor(double percentage) {
    if (percentage >= 90) return AppDesign.emerald;
    if (percentage >= 60) return AppDesign.gold;
    return AppDesign.warning;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mutashabihatProvider);
    final percentage = state.examPercentage;
    final accent = _accentColor(percentage);
    final message = _feedbackMessage(percentage);

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'نتيجة المتشابهات',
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
                width: 164,
                height: 164,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 164,
                      height: 164,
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
                          '${state.totalCorrectAnswers}/${state.totalSlots}',
                          style: AppTypography.caption(
                            color: AppDesign.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesign.space32),
              PremiumCard(
                margin: EdgeInsets.zero,
                borderColor: accent.withValues(alpha: 0.4),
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
                      value: '${state.totalCorrectAnswers}',
                      color: AppDesign.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statBox(
                      label: 'إجمالي المواضع',
                      value: '${state.totalSlots}',
                      color: AppDesign.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesign.space32),
              if (state.groups.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ref.read(mutashabihatProvider.notifier).startExam();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MutashabihExamScreen(),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppDesign.gold,
                      side: BorderSide(
                        color: AppDesign.gold.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDesign.radius12),
                      ),
                    ),
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(
                      'إعادة الاختبار',
                      style: AppTypography.arabicBody(
                        color: AppDesign.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  backgroundColor: AppDesign.gold,
                  onPressed: () {
                    ref.read(mutashabihatProvider.notifier).resetExam();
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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: Column(
        children: [
          Text(value, style: AppTypography.numberMedium(color: color)),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption(color: AppDesign.textSecondary),
          ),
        ],
      ),
    );
  }
}
