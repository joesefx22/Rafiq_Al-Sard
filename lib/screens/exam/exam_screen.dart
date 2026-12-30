import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/exam_provider.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/premium_card.dart';
import 'exam_result_screen.dart';

class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  bool answered = false;
  bool showHint = false;
  bool _navigatedToResult = false;

  @override
  Widget build(BuildContext context) {
    final examState = ref.watch(examProvider);
    final question = examState.currentQuestion;

    if (examState.finished || question == null) {
      if (!_navigatedToResult) {
        _navigatedToResult = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ExamResultScreen()),
          );
        });
      }
      return const Scaffold(
        backgroundColor: AppDesign.bgDeep,
        body: Center(child: CircularProgressIndicator(color: AppDesign.gold)),
      );
    }

    final surahTitle =
        QuranHelpers.formatSurahTitle(question.targetAyah.soraName);
    final isHard = question.difficulty == Difficulty.hard;

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'السؤال ${examState.currentIndex + 1} / ${examState.totalQuestions}',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppDesign.goldSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppDesign.goldBorder),
                ),
                child: Text(
                  question.difficulty.labelAr,
                  style: AppTypography.caption(
                    color: AppDesign.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (examState.currentIndex + 1) / examState.totalQuestions,
            backgroundColor: AppDesign.surface,
            color: AppDesign.gold,
            minHeight: 4,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (isHard)
                  _buildHardPromptCard(question, surahTitle)
                else if (question.contextAyat.isNotEmpty) ...[
                  Text(
                    question.contextAyat.length == 1
                        ? 'الآية السابقة:'
                        : 'الآيات السابقة:',
                    style: AppTypography.caption(
                      color: AppDesign.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final ctx in question.contextAyat)
                    PremiumCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${QuranHelpers.formatSurahTitle(ctx.soraName)} • آية ${ctx.ayaNo}',
                            style: AppTypography.caption(
                              color: AppDesign.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${QuranHelpers.cleanAyahText(ctx.ayaText)}${QuranHelpers.formatAyahEndMarker(ctx.ayaNo)}',
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: AppTypography.quranAyah(
                              color: AppDesign.textPrimary,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                ] else
                  PremiumCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    borderColor: AppDesign.goldBorder,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          color: AppDesign.gold,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'بداية $surahTitle',
                            style: AppTypography.arabicSubtitle(
                              color: AppDesign.gold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 28, color: AppDesign.goldBorder),
                Text(
                  isHard ? 'أكمل هذه الآية:' : 'أكمل الآية التالية:',
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.textPrimary,
                    fontSize: 16.5,
                  ),
                ),
                const SizedBox(height: 10),
                if (!answered) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => setState(() => showHint = !showHint),
                      icon: Icon(
                        showHint
                            ? Icons.visibility_off_outlined
                            : Icons.lightbulb_outline_rounded,
                        color: AppDesign.gold,
                        size: 18,
                      ),
                      label: Text(
                        showHint ? 'إخفاء التلميح' : 'إظهار تلميح',
                        style: AppTypography.caption(
                          color: AppDesign.gold,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: AppDesign.fastDuration,
                    curve: Curves.easeOutCubic,
                    child: showHint
                        ? Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppDesign.goldSoft,
                              borderRadius:
                                  BorderRadius.circular(AppDesign.radius12),
                              border: Border.all(color: AppDesign.goldBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.lightbulb_rounded,
                                      color: AppDesign.gold,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        isHard
                                            ? '$surahTitle • صفحة ${question.targetAyah.page} • الجزء ${question.targetAyah.jozz}'
                                            : surahTitle,
                                        style: AppTypography.caption(
                                          color: AppDesign.gold,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  QuranHelpers.firstWords(
                                    question.targetAyah.ayaText,
                                    count: 2,
                                  ),
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.quranAyah(
                                    color: AppDesign.textPrimary,
                                    fontSize: 20,
                                    height: 1.7,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
                AnimatedSwitcher(
                  duration: AppDesign.normalDuration,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: answered
                      ? PremiumCard(
                          key: const ValueKey('revealed'),
                          margin: EdgeInsets.zero,
                          borderColor: AppDesign.gold,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _metaChip(surahTitle),
                                  _metaChip(
                                    'آية ${question.targetAyah.ayaNo}',
                                  ),
                                  _metaChip(
                                    'صفحة ${question.targetAyah.page}',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${QuranHelpers.cleanAyahText(question.targetAyah.ayaText)}${QuranHelpers.formatAyahEndMarker(question.targetAyah.ayaNo)}',
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.rtl,
                                style: AppTypography.quranAyah(
                                  color: AppDesign.gold,
                                ),
                              ),
                            ],
                          ),
                        )
                      : PremiumCard(
                          key: const ValueKey('hidden'),
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.record_voice_over_outlined,
                                  color: AppDesign.textSecondary
                                      .withValues(alpha: 0.7),
                                  size: 28,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'تسميع الآية التالية...',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.arabicBody(
                                    color: AppDesign.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: !answered
                  ? Row(
                      children: [
                        Expanded(
                          child: _answerButton('أجبت صح', true, () {
                            ref.read(examProvider.notifier).answerCorrect();
                            setState(() => answered = true);
                          }),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _answerButton('لم أجب', false, () {
                            ref.read(examProvider.notifier).answerWrong();
                            setState(() => answered = true);
                          }),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: AnimatedButton(
                            backgroundColor: AppDesign.gold,
                            onPressed: () {
                              ref.read(examProvider.notifier).nextQuestion();
                              setState(() {
                                answered = false;
                                showHint = false;
                              });
                            },
                            child: Text(
                              examState.currentIndex + 1 >=
                                      examState.totalQuestions
                                  ? 'عرض النتيجة'
                                  : 'التالي',
                              textAlign: TextAlign.center,
                              style: AppTypography.arabicBody(
                                color: AppDesign.bgDeep,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedButton(
                          backgroundColor: AppDesign.dangerBg,
                          onPressed: () =>
                              ref.read(examProvider.notifier).finishExam(),
                          child: Text(
                            'إنهاء',
                            style: AppTypography.arabicBody(
                              color: AppDesign.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHardPromptCard(ExamQuestion question, String surahTitle) {
    return PremiumCard(
      margin: EdgeInsets.zero,
      borderColor: AppDesign.goldBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _metaChip(surahTitle),
              _metaChip('آية ${question.targetAyah.ayaNo}'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            QuranHelpers.firstWords(question.targetAyah.ayaText, count: 3),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTypography.quranAyah(
              color: AppDesign.textPrimary,
              fontSize: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppDesign.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesign.glassBorder),
      ),
      child: Text(
        label,
        style: AppTypography.caption(
          color: AppDesign.gold,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _answerButton(String label, bool isCorrect, VoidCallback onTap) {
    final bg = isCorrect
        ? AppDesign.success.withValues(alpha: 0.16)
        : AppDesign.dangerBg;
    final fg = isCorrect ? AppDesign.success : AppDesign.danger;
    return AnimatedButton(
      backgroundColor: bg,
      onPressed: onTap,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTypography.arabicBody(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
