import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../providers/mistakes_provider.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';
import 'exam_screen.dart';

class ExamSetupScreen extends ConsumerStatefulWidget {
  final bool autoLoad;

  const ExamSetupScreen({
    super.key,
    this.autoLoad = true,
  });

  @override
  ConsumerState<ExamSetupScreen> createState() => _ExamSetupScreenState();
}

class _ExamSetupScreenState extends ConsumerState<ExamSetupScreen> {
  Difficulty _selectedDifficulty = Difficulty.medium;
  int? _selectedCount = 15;
  bool _starting = false;

  static const List<int?> _countOptions = [5, 10, 15, null];

  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      Future.microtask(() {
        if (!mounted) return;
        final state = ref.read(mistakesProvider);
        ref
            .read(mistakesProvider.notifier)
            .loadMistakes(silent: !state.isLoading);
      });
    }
  }

  Future<void> _startExam(int availableCount) async {
    if (_starting) return;
    if (availableCount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد أخطاء متاحة للاختبار حالياً')),
      );
      return;
    }

    setState(() => _starting = true);
    try {
      await ref.read(examProvider.notifier).startExam(
            _selectedDifficulty,
            maxQuestions: _selectedCount ?? 0,
          );
      if (!mounted) return;
      if (ref.read(examProvider).questions.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExamScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد أخطاء للاختبار')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _starting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mistakesState = ref.watch(mistakesProvider);
    final availableCount = mistakesState.mistakes.length;

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'اختبار الأخطاء',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDesign.space16),
              children: [
                HeroCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.all(AppDesign.space20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppDesign.goldSoft,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppDesign.goldBorder),
                        ),
                        child: const Icon(
                          Icons.quiz_outlined,
                          size: 40,
                          color: AppDesign.gold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'اختبر نفسك في الآيات التي أخطأت فيها سابقاً',
                        textAlign: TextAlign.center,
                        style: AppTypography.arabicSubtitle(
                          color: AppDesign.textPrimary,
                          fontSize: 16.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: availableCount > 0
                              ? AppDesign.goldSoft
                              : AppDesign.surfaceLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: availableCount > 0
                                ? AppDesign.goldBorder
                                : AppDesign.glassBorder,
                          ),
                        ),
                        child: mistakesState.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppDesign.gold,
                                ),
                              )
                            : Text(
                                availableCount > 0
                                    ? 'المواضع المتاحة للاختبار: $availableCount آية'
                                    : 'لا توجد أخطاء مسجلة حالياً',
                                textAlign: TextAlign.center,
                                style: AppTypography.caption(
                                  color: availableCount > 0
                                      ? AppDesign.gold
                                      : AppDesign.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesign.space24),
                Text(
                  'مستوى الصعوبة',
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.gold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                for (final difficulty in Difficulty.values)
                  _buildDifficultyCard(difficulty),
                const SizedBox(height: AppDesign.space20),
                Text(
                  'عدد الأسئلة',
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.gold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _countOptions.map((count) {
                    final selected = _selectedCount == count;
                    final label = count == null ? 'الكل' : '$count';
                    return ChoiceChip(
                      label: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          label,
                          style: AppTypography.arabicBody(
                            color: selected
                                ? AppDesign.bgDeep
                                : AppDesign.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppDesign.gold,
                      backgroundColor: AppDesign.surface,
                      side: BorderSide(
                        color:
                            selected ? AppDesign.gold : AppDesign.glassBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedCount = count),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: Opacity(
                  opacity: availableCount > 0 ? 1.0 : 0.55,
                  child: AnimatedButton(
                    backgroundColor: AppDesign.gold,
                    onPressed: _starting
                        ? null
                        : () => _startExam(availableCount),
                    child: _starting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppDesign.bgDeep,
                              ),
                            ),
                          )
                        : Text(
                            'ابدأ الاختبار',
                            textAlign: TextAlign.center,
                            style: AppTypography.arabicBody(
                              color: AppDesign.bgDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyCard(Difficulty difficulty) {
    final selected = _selectedDifficulty == difficulty;
    return GestureDetector(
      onTap: () => setState(() => _selectedDifficulty = difficulty),
      child: PremiumCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderColor: selected
            ? AppDesign.gold
            : AppDesign.gold.withValues(alpha: 0.16),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppDesign.gold : AppDesign.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    difficulty.labelAr,
                    style: AppTypography.arabicSubtitle(
                      color: selected
                          ? AppDesign.gold
                          : AppDesign.textPrimary,
                      fontSize: 15.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    difficulty.descriptionAr,
                    style: AppTypography.caption(
                      color: AppDesign.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
