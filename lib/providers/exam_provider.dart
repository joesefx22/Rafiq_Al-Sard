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
  final List<Ayah> contextAyat;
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
    if (mistakeAyatIds.isEmpty) return;

    mistakeAyatIds.shuffle(Random());
    final limitedIds = mistakeAyatIds.take(15).toList(); // حد أقصى 15 سؤال

    List<ExamQuestion> examQuestions = [];
    for (final id in limitedIds) {
      final ayah = await _quranRepo.getAyah(id);
      if (ayah == null) continue;

      List<Ayah> context = [];
      if (difficulty == Difficulty.easy || difficulty == Difficulty.medium) {
        // آيتان سابقتان (أو حسب الاتفاق الأصلي)
        for (int i = 2; i >= 1; i--) {
          final ctx = await _quranRepo.getAyah(id - i);
          if (ctx != null) context.add(ctx);
        }
      } else { // hard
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