import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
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
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('السؤال ${examState.currentIndex + 1} / ${examState.totalQuestions}', style: AppTypography.arabicBody()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (examState.currentIndex + 1) / examState.totalQuestions,
              backgroundColor: AppColors.tertiaryBg,
              color: AppColors.primaryAccent,
              minHeight: 4,
            ),
            const SizedBox(height: 20),
            ...question.contextAyat.map((ayah) => PremiumCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Text(ayah.ayaText, textAlign: TextAlign.right, style: AppTypography.quranAyah()),
            )),
            const Divider(height: 30, color: AppColors.primaryAccent),
            Text('أكمل الآية التالية:', style: AppTypography.arabicTitle()),
            const SizedBox(height: 20),
            if (!answered)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _answerButton('أجاب صح', true, () {
                    ref.read(examProvider.notifier).answerCorrect();
                    setState(() => answered = true);
                  }),
                  _answerButton('أجاب خطأ', false, () {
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
                    child: Text('التالي', style: AppTypography.arabicBody(color: Colors.white)),
                  ),
                  AnimatedButton(
                    backgroundColor: AppColors.singleMistakeBg,
                    onPressed: () => ref.read(examProvider.notifier).finishExam(),
                    child: Text('إنهاء', style: AppTypography.arabicBody(color: AppColors.singleMistakeFg)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _answerButton(String label, bool isCorrect, VoidCallback onTap) {
    final Color bg = isCorrect ? AppColors.success.withOpacity(0.15) : AppColors.singleMistakeBg;
    final Color fg = isCorrect ? AppColors.success : AppColors.singleMistakeFg;
    return AnimatedButton(
      backgroundColor: bg,
      onPressed: onTap,
      child: Text(label, style: AppTypography.arabicBody(color: fg)),
    );
  }
}