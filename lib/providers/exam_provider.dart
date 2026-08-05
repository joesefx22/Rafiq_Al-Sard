import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/mistake_repository.dart';
import '../repositories/quran_repository.dart';
import '../models/ayah.dart';

enum Difficulty { easy, medium, hard }

class ExamState {
  final bool isActive;
  final List<ExamQuestion> questions;
  final int currentIndex;
  final int correctCount;
  final int wrongCount;
  final bool finished;

  const ExamState({
    required this.isActive,
    required this.questions,
    required this.currentIndex,
    required this.correctCount,
    required this.wrongCount,
    this.finished = false,
  });

  int get totalAnswered => correctCount + wrongCount;
  int get totalQuestions => questions.length;

  ExamQuestion? get currentQuestion =>
      (currentIndex < questions.length) ? questions[currentIndex] : null;

  ExamState copyWith({
    bool? isActive,
    List<ExamQuestion>? questions,
    int? currentIndex,
    int? correctCount,
    int? wrongCount,
    bool? finished,
  }) {
    return ExamState(
      isActive: isActive ?? this.isActive,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      finished: finished ?? this.finished,
    );
  }
}

class ExamQuestion {
  final Ayah targetAyah;
  final List<Ayah> contextAyat; // الآيات السابقة حسب الصعوبة
  final Difficulty difficulty;

  ExamQuestion({
    required this.targetAyah,
    required this.contextAyat,
    required this.difficulty,
  });
}

class ExamNotifier extends StateNotifier<ExamState> {
  final MistakeRepository _mistakeRepo = MistakeRepository();
  final QuranRepository _quranRepo = QuranRepository();

  ExamNotifier() : super(const ExamState(
    isActive: false,
    questions: [],
    currentIndex: 0,
    correctCount: 0,
    wrongCount: 0,
  ));

  Future<void> startExam(Difficulty difficulty) async {
    final mistakeAyatIds = (await _mistakeRepo.getAllMistakes()).map((m) => m.ayahId).toList();
    if (mistakeAyatIds.isEmpty) return; // لا أخطاء

    mistakeAyatIds.shuffle(Random());
    List<ExamQuestion> examQuestions = [];
    for (final id in mistakeAyatIds) {
      final ayah = await _quranRepo.getAyah(id);
      if (ayah == null) continue;

      // جلب آيات السياق حسب الصعوبة
      List<Ayah> context = [];
      if (difficulty == Difficulty.easy) {
        // آيتان سابقتان
        for (int i = 2; i >= 1; i--) {
          final ctx = await _quranRepo.getAyah(id - i);
          if (ctx != null) context.add(ctx);
        }
      } else if (difficulty == Difficulty.medium) {
        // آيتان سابقتان
        for (int i = 2; i >= 1; i--) {
          final ctx = await _quranRepo.getAyah(id - i);
          if (ctx != null) context.add(ctx);
        }
      } else { // hard
        // آية واحدة سابقة فقط
        final ctx = await _quranRepo.getAyah(id - 1);
        if (ctx != null) context.add(ctx);
      }

      examQuestions.add(ExamQuestion(
        targetAyah: ayah,
        contextAyat: context,
        difficulty: difficulty,
      ));
    }

    state = ExamState(
      isActive: true,
      questions: examQuestions,
      currentIndex: 0,
      correctCount: 0,
      wrongCount: 0,
    );
  }

  void answerCorrect() {
    if (!state.isActive || state.currentIndex >= state.totalQuestions) return;
    state = state.copyWith(correctCount: state.correctCount + 1);
  }

  void answerWrong() {
    if (!state.isActive || state.currentIndex >= state.totalQuestions) return;
    // زيادة exam_count للآية الحالية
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

  double get scorePercentage {
    if (state.totalAnswered == 0) return 0;
    return (state.correctCount / state.totalAnswered) * 100;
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