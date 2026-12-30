import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mistake.dart';
import '../repositories/mistake_repository.dart';
import '../repositories/quran_repository.dart';

class MistakesState {
  final List<MistakeWithAyah> mistakes;
  final bool isLoading;
  final String? error;

  const MistakesState({
    required this.mistakes,
    this.isLoading = false,
    this.error,
  });

  MistakesState copyWith({
    List<MistakeWithAyah>? mistakes,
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
  final MistakeRepository _repo;

  MistakesNotifier({
    MistakeRepository? repository,
    MistakesState? initialState,
  })  : _repo = repository ?? MistakeRepository(),
        super(initialState ?? const MistakesState(mistakes: [], isLoading: true));

  Future<void> loadMistakes({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      state = state.copyWith(isLoading: true);
    }
    try {
      final list = await _repo.getMistakesWithAyah();
      if (!mounted) return;
      state = state.copyWith(mistakes: list, isLoading: false, error: null);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  MistakeWithAyah _buildOptimisticMistake(
    int ayahId, {
    required int recitationCount,
    required int examCount,
  }) {
    final cached = QuranRepository().getCachedAyah(ayahId);
    return MistakeWithAyah(
      ayahId: ayahId,
      recitationCount: recitationCount,
      examCount: examCount,
      soraName: cached?.soraName ?? '',
      ayaNo: cached?.ayaNo ?? 0,
      ayaText: cached?.ayaText ?? '',
      page: cached?.page ?? 1,
      jozz: cached?.jozz ?? 1,
      sora: cached?.sora,
    );
  }

  Future<void> addRecitationMistake(int ayahId) async {
    // تحديث محلي فوري لتحسين تجربة المستخدم
    final currentMistakes = List<MistakeWithAyah>.from(state.mistakes);
    final index = currentMistakes.indexWhere((m) => m.ayahId == ayahId);
    if (index != -1) {
      final old = currentMistakes[index];
      currentMistakes[index] = old.copyWith(
        recitationCount: old.recitationCount + 1,
      );
    } else {
      currentMistakes.add(
        _buildOptimisticMistake(ayahId, recitationCount: 1, examCount: 0),
      );
    }
    state = state.copyWith(mistakes: currentMistakes);

    // ثم المزامنة مع قاعدة البيانات
    await _repo.addRecitationMistake(ayahId);
    await loadMistakes(silent: true);
  }

  Future<void> decrementRecitationMistake(int ayahId) async {
    final currentMistakes = List<MistakeWithAyah>.from(state.mistakes);
    final index = currentMistakes.indexWhere((m) => m.ayahId == ayahId);
    if (index != -1) {
      final old = currentMistakes[index];
      if (old.recitationCount > 0) {
        final nextRecitation = old.recitationCount - 1;
        if (nextRecitation == 0 && old.examCount == 0) {
          currentMistakes.removeAt(index);
        } else {
          currentMistakes[index] = old.copyWith(
            recitationCount: nextRecitation,
          );
        }
        state = state.copyWith(mistakes: currentMistakes);
      }
    }

    await _repo.decrementRecitationMistake(ayahId);
    await loadMistakes(silent: true);
  }

  Future<void> addExamMistake(int ayahId) async {
    final currentMistakes = List<MistakeWithAyah>.from(state.mistakes);
    final index = currentMistakes.indexWhere((m) => m.ayahId == ayahId);
    if (index != -1) {
      final old = currentMistakes[index];
      currentMistakes[index] = old.copyWith(
        examCount: old.examCount + 1,
      );
    } else {
      currentMistakes.add(
        _buildOptimisticMistake(ayahId, recitationCount: 0, examCount: 1),
      );
    }
    state = state.copyWith(mistakes: currentMistakes);

    await _repo.addExamMistake(ayahId);
    await loadMistakes(silent: true);
  }

  Future<void> deleteMistake(int ayahId) async {
    final updated = state.mistakes.where((m) => m.ayahId != ayahId).toList();
    state = state.copyWith(mistakes: updated);

    await _repo.deleteMistake(ayahId);
    await loadMistakes(silent: true);
  }

  Future<void> clearAllMistakes() async {
    state = state.copyWith(mistakes: []);

    await _repo.clearAllMistakes();
    await loadMistakes(silent: true);
  }

  MistakeWithAyah? getMistakeByAyahId(int ayahId) {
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