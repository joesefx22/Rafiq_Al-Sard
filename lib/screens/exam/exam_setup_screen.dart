import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';
import 'exam_screen.dart';

class ExamSetupScreen extends ConsumerStatefulWidget {
  const ExamSetupScreen({super.key});

  @override
  ConsumerState<ExamSetupScreen> createState() => _ExamSetupScreenState();
}

class _ExamSetupScreenState extends ConsumerState<ExamSetupScreen> {
  Difficulty _selectedDifficulty = Difficulty.easy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(title: Text('اختبار الأخطاء', style: AppTypography.arabicTitle())),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('مستوى الصعوبة', style: AppTypography.arabicTitle(color: AppColors.primaryAccent)),
            const SizedBox(height: 16),
            _buildDifficultyOption(Difficulty.easy, 'سهل', 'آيتان سابقتان + اسم السورة والصفحة'),
            const SizedBox(height: 10),
            _buildDifficultyOption(Difficulty.medium, 'متوسط', 'آيتان سابقتان فقط'),
            const SizedBox(height: 10),
            _buildDifficultyOption(Difficulty.hard, 'صعب', 'آية واحدة سابقة فقط'),
            const SizedBox(height: 30),
            AnimatedButton(
              backgroundColor: AppColors.primaryAccent,
              onPressed: () async {
                await ref.read(examProvider.notifier).startExam(_selectedDifficulty);
                if (ref.read(examProvider).questions.isNotEmpty) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamScreen()));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('لا توجد أخطاء للاختبار')),
                  );
                }
              },
              child: Text('ابدأ الاختبار', style: AppTypography.arabicBody(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyOption(Difficulty diff, String title, String desc) {
    final isSelected = _selectedDifficulty == diff;
    return GestureDetector(
      onTap: () => setState(() => _selectedDifficulty = diff),
      child: PremiumCard(
        borderColor: isSelected ? AppColors.primaryAccent.withOpacity(0.6) : null,
        child: Row(
          children: [
            Radio<Difficulty>(
              value: diff,
              groupValue: _selectedDifficulty,
              activeColor: AppColors.primaryAccent,
              onChanged: (val) => setState(() => _selectedDifficulty = val!),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.arabicBody()),
                  const SizedBox(height: 4),
                  Text(desc, style: AppTypography.caption()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}