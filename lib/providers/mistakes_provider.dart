import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mistake.dart';
import '../repositories/mistake_repository.dart';
import 'dart:async';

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
    await _repo.addRecitationMistake(ayahId);
    // تحديث القائمة بعد الإضافة (للتأكد من ظهور الخطأ الجديد)
    await loadMistakes();
  }

  Future<void> addExamMistake(int ayahId) async {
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