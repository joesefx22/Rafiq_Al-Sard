import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../widgets/animated_button.dart';
import 'exam_screen.dart';

class ExamSetupScreen extends ConsumerStatefulWidget {
  const ExamSetupScreen({super.key});

  @override
  ConsumerState<ExamSetupScreen> createState() => _ExamSetupScreenState();
}

class _ExamSetupScreenState extends ConsumerState<ExamSetupScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('اختبار الأخطاء', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.quiz_outlined, size: 80, color: AppDesign.gold.withValues(alpha: 0.7)),
              const SizedBox(height: AppDesign.space24),
              Text(
                'اختبر نفسك في الآيات التي أخطأت فيها سابقاً',
                textAlign: TextAlign.center,
                style: AppTypography.arabicBody(color: AppDesign.textSecondary),
              ),
              const SizedBox(height: 40), // تم التصحيح
              AnimatedButton(
                backgroundColor: AppDesign.gold,
                onPressed: () async {
                  await ref.read(examProvider.notifier).startExam(Difficulty.medium);
                  if (!mounted) return;
                  if (ref.read(examProvider).questions.isNotEmpty) {
                    if (mounted) { // تأكيد آخر للسياق
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamScreen()));
                    }
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('لا توجد أخطاء للاختبار')),
                      );
                    }
                  }
                },
                child: Text('ابدأ الاختبار', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}