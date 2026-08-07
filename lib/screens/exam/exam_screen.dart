import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';
import 'exam_result_screen.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  bool answered = false;

  @override
  Widget build(BuildContext context) {
    final examState = ref.watch(examProvider);
    final question = examState.currentQuestion;

    if (examState.finished || question == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ExamResultScreen()));
      });
      return const SizedBox();
    }

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('السؤال ${examState.currentIndex + 1} / ${examState.totalQuestions}',
            style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (examState.currentIndex + 1) / examState.totalQuestions,
              backgroundColor: AppDesign.surface,
              color: AppDesign.gold,
              minHeight: 4,
            ),
            const SizedBox(height: 20),
            // عرض أول آية من السياق فقط
            if (question.contextAyat.isNotEmpty)
              PremiumCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: Text(question.contextAyat.first.ayaText, textAlign: TextAlign.right,
                    style: AppTypography.quranAyah(color: AppDesign.textPrimary)),
              ),
            const Divider(height: 30, color: AppDesign.gold),
            Text('أكمل الآية التالية:', style: AppTypography.arabicTitle(color: AppDesign.textPrimary)),
            const SizedBox(height: 12),
            // الآية المستهدفة تظهر بعد الإجابة فقط
            if (answered)
              PremiumCard(
                margin: EdgeInsets.zero,
                child: Text(question.targetAyah.ayaText, textAlign: TextAlign.right,
                    style: AppTypography.quranAyah(color: AppDesign.gold)),
              )
            else
              PremiumCard(
                margin: EdgeInsets.zero,
                child: Text('...', textAlign: TextAlign.center,
                    style: AppTypography.quranAyah(color: AppDesign.textSecondary)),
              ),
            const SizedBox(height: 20),
            if (!answered)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _answerButton('أجاب صح', true, () {
                    ref.read(examProvider.notifier).answerCorrect();
                    setState(() => answered = true);
                  }),
                  _answerButton('لم يجب', false, () {
                    ref.read(examProvider.notifier).answerWrong();
                    setState(() => answered = true);
                  }),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AnimatedButton(
                    onPressed: () {
                      ref.read(examProvider.notifier).nextQuestion();
                      setState(() => answered = false);
                    },
                    child: Text('التالي', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
                  ),
                  AnimatedButton(
                    backgroundColor: AppDesign.dangerBg,
                    onPressed: () => ref.read(examProvider.notifier).finishExam(),
                    child: Text('إنهاء', style: AppTypography.arabicBody(color: AppDesign.danger)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _answerButton(String label, bool isCorrect, VoidCallback onTap) {
    final bg = isCorrect ? AppDesign.success.withOpacity(0.15) : AppDesign.dangerBg;
    final fg = isCorrect ? AppDesign.success : AppDesign.danger;
    return AnimatedButton(
      backgroundColor: bg,
      onPressed: onTap,
      child: Text(label, style: AppTypography.arabicBody(color: fg)),
    );
  }
}