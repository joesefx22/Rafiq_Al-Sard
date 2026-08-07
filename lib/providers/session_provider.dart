import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionState {
  final bool isRunning;
  final DateTime? startedAt;
  final int currentPage;
  final int startPage;
  final Set<int> mistakes;
  final bool finished;

  const SessionState({
    required this.isRunning,
    this.startedAt,
    required this.currentPage,
    required this.startPage,
    required this.mistakes,
    this.finished = false,
  });

  int get mistakesCount => mistakes.length;

  SessionState copyWith({
    bool? isRunning,
    DateTime? startedAt,
    int? currentPage,
    int? startPage,
    Set<int>? mistakes,
    bool? finished,
  }) {
    return SessionState(
      isRunning: isRunning ?? this.isRunning,
      startedAt: startedAt ?? this.startedAt,
      currentPage: currentPage ?? this.currentPage,
      startPage: startPage ?? this.startPage,
      mistakes: mistakes ?? this.mistakes,
      finished: finished ?? this.finished,
    );
  }
}

class SessionNotifier extends StateNotifier<SessionState> {
  SessionNotifier() : super(const SessionState(
    isRunning: false,
    currentPage: 1,
    startPage: 1,
    mistakes: {},
  ));

  void start({required int page}) {
    state = SessionState(
      isRunning: true,
      startedAt: DateTime.now(),
      currentPage: page,
      startPage: page,
      mistakes: {},
    );
  }

  void changePage(int page) {
    if (page < 1 || page > 604) return;
    if (!state.isRunning) return;
    state = state.copyWith(currentPage: page);
  }

  bool addMistake(int ayahId) {
    if (!state.isRunning) return false;
    if (state.mistakes.contains(ayahId)) return false;
    final updatedMistakes = Set<int>.from(state.mistakes)..add(ayahId);
    state = state.copyWith(mistakes: updatedMistakes);
    return true;
  }

  void finish() {
    state = state.copyWith(isRunning: false, finished: true);
  }

  void reset() {
    state = const SessionState(
      isRunning: false,
      currentPage: 1,
      startPage: 1,
      mistakes: {},
    );
  }
}

final sessionProvider = StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier();
});