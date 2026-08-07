import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mistake.dart';
import '../repositories/mistake_repository.dart';

class MistakesState {
  final List<Mistake> mistakes;
  final bool isLoading;
  final String? error;

  const MistakesState({
    required this.mistakes,
    this.isLoading = false,
    this.error,
  });

  MistakesState copyWith({
    List<Mistake>? mistakes,
    bool? isLoading,
    String? error,
  }) {
    return MistakesState(
      mistakes: mistakes ?? this.mistakes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MistakesNotifier extends StateNotifier<MistakesState> {
  final MistakeRepository _repo = MistakeRepository();

  MistakesNotifier() : super(const MistakesState(mistakes: [], isLoading: true));

  Future<void> loadMistakes() async {
    state = state.copyWith(isLoading: true);
    try {
      final list = await _repo.getAllMistakes();
      state = state.copyWith(mistakes: list, isLoading: false, error: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addRecitationMistake(int ayahId) async {
    // تحديث محلي فوري لتحسين تجربة المستخدم
    final currentMistakes = List<Mistake>.from(state.mistakes);
    final index = currentMistakes.indexWhere((m) => m.ayahId == ayahId);
    if (index != -1) {
      final old = currentMistakes[index];
      currentMistakes[index] = Mistake(
        ayahId: old.ayahId,
        recitationCount: old.recitationCount + 1,
        examCount: old.examCount,
      );
    } else {
      currentMistakes.add(Mistake(ayahId: ayahId, recitationCount: 1, examCount: 0));
    }
    state = state.copyWith(mistakes: currentMistakes);

    // ثم المزامنة مع قاعدة البيانات
    await _repo.addRecitationMistake(ayahId);
    await loadMistakes();
  }

  Future<void> addExamMistake(int ayahId) async {
    final currentMistakes = List<Mistake>.from(state.mistakes);
    final index = currentMistakes.indexWhere((m) => m.ayahId == ayahId);
    if (index != -1) {
      final old = currentMistakes[index];
      currentMistakes[index] = Mistake(
        ayahId: old.ayahId,
        recitationCount: old.recitationCount,
        examCount: old.examCount + 1,
      );
    } else {
      currentMistakes.add(Mistake(ayahId: ayahId, recitationCount: 0, examCount: 1));
    }
    state = state.copyWith(mistakes: currentMistakes);

    await _repo.addExamMistake(ayahId);
    await loadMistakes();
  }

  Mistake? getMistakeByAyahId(int ayahId) {
    try {
      return state.mistakes.firstWhere((m) => m.ayahId == ayahId);
    } catch (_) {
      return null;
    }
  }
}

final mistakesProvider = StateNotifierProvider<MistakesNotifier, MistakesState>((ref) {
  return MistakesNotifier();
});