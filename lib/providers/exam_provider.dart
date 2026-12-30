import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ayah.dart';
import '../models/exam_question.dart';
import '../repositories/mistake_repository.dart';
import '../repositories/quran_repository.dart';

export '../models/exam_question.dart';

class ExamState {
  final bool isActive;
  final List<ExamQuestion> questions;
  final int currentIndex;
  final int correctCount;
  final int wrongCount;
  final bool finished;
  final Difficulty difficulty;

  const ExamState({
    required this.isActive,
    required this.questions,
    required this.currentIndex,
    required this.correctCount,
    required this.wrongCount,
    this.finished = false,
    this.difficulty = Difficulty.medium,
  });

  int get totalAnswered => correctCount + wrongCount;
  int get totalQuestions => questions.length;

  ExamQuestion? get currentQuestion =>
      (currentIndex < questions.length) ? questions[currentIndex] : null;

  double get scorePercentage {
    if (totalAnswered == 0) return 0;
    return (correctCount / totalAnswered) * 100;
  }

  ExamState copyWith({
    bool? isActive,
    List<ExamQuestion>? questions,
    int? currentIndex,
    int? correctCount,
    int? wrongCount,
    bool? finished,
    Difficulty? difficulty,
  }) {
    return ExamState(
      isActive: isActive ?? this.isActive,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      finished: finished ?? this.finished,
      difficulty: difficulty ?? this.difficulty,
    );
  }
}

class ExamNotifier extends StateNotifier<ExamState> {
  final MistakeRepository _mistakeRepo;
  final QuranRepository _quranRepo;
  final Random _random;

  ExamNotifier({
    MistakeRepository? mistakeRepository,
    QuranRepository? quranRepository,
    Random? random,
    ExamState? initialState,
  })  : _mistakeRepo = mistakeRepository ?? MistakeRepository(),
        _quranRepo = quranRepository ?? QuranRepository(),
        _random = random ?? Random(),
        super(
          initialState ??
              const ExamState(
                isActive: false,
                questions: [],
                currentIndex: 0,
                correctCount: 0,
                wrongCount: 0,
              ),
        );

  Future<void> startExam(
    Difficulty difficulty, {
    int maxQuestions = 15,
  }) async {
    final mistakeAyatIds =
        (await _mistakeRepo.getAllMistakes()).map((m) => m.ayahId).toList();
    if (mistakeAyatIds.isEmpty) {
      if (!mounted) return;
      state = ExamState(
        isActive: false,
        questions: const [],
        currentIndex: 0,
        correctCount: 0,
        wrongCount: 0,
        difficulty: difficulty,
      );
      return;
    }

    mistakeAyatIds.shuffle(_random);
    final selectedIds = maxQuestions > 0
        ? mistakeAyatIds.take(maxQuestions).toList()
        : mistakeAyatIds;

    final examQuestions = <ExamQuestion>[];
    for (final id in selectedIds) {
      final ayah = await _quranRepo.getAyah(id);
      if (ayah == null) continue;

      final List<Ayah> sameSurahContext = [];
      if (difficulty != Difficulty.hard) {
        for (int i = 3; i >= 1; i--) {
          final ctx = await _quranRepo.getAyah(id - i);
          if (ctx != null && ctx.sora == ayah.sora) {
            sameSurahContext.add(ctx);
          }
        }
      }

      final List<Ayah> contextForDifficulty;
      switch (difficulty) {
        case Difficulty.easy:
          contextForDifficulty = sameSurahContext;
        case Difficulty.medium:
          contextForDifficulty = sameSurahContext.isNotEmpty
              ? [sameSurahContext.last]
              : const <Ayah>[];
        case Difficulty.hard:
          contextForDifficulty = const <Ayah>[];
      }

      examQuestions.add(
        ExamQuestion(
          targetAyah: ayah,
          contextAyat: contextForDifficulty,
          difficulty: difficulty,
        ),
      );
    }

    if (!mounted) return;
    state = ExamState(
      isActive: examQuestions.isNotEmpty,
      questions: examQuestions,
      currentIndex: 0,
      correctCount: 0,
      wrongCount: 0,
      finished: false,
      difficulty: difficulty,
    );
  }

  void answerCorrect() {
    if (!state.isActive || state.currentIndex >= state.totalQuestions) return;
    state = state.copyWith(correctCount: state.correctCount + 1);
  }

  void answerWrong() {
    if (!state.isActive || state.currentIndex >= state.totalQuestions) return;
    final ayahId = state.currentQuestion?.targetAyah.id;
    if (ayahId != null) {
      _mistakeRepo.addExamMistake(ayahId);
    }
    state = state.copyWith(wrongCount: state.wrongCount + 1);
  }

  void nextQuestion() {
    if (state.currentIndex + 1 >= state.totalQuestions) {
      state = state.copyWith(finished: true, isActive: false);
    } else {
      state = state.copyWith(currentIndex: state.currentIndex + 1);
    }
  }

  void finishExam() {
    state = state.copyWith(finished: true, isActive: false);
  }

  void reset() {
    state = const ExamState(
      isActive: false,
      questions: [],
      currentIndex: 0,
      correctCount: 0,
      wrongCount: 0,
    );
  }
}

final examProvider = StateNotifierProvider<ExamNotifier, ExamState>((ref) {
  return ExamNotifier();
});
