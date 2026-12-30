import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionState {
  final bool isRunning;
  final bool isPaused;
  final DateTime? startedAt;
  final int elapsedSeconds;
  final int currentPage;
  final int startPage;
  final Set<int> mistakes;
  final bool finished;

  const SessionState({
    required this.isRunning,
    this.isPaused = false,
    this.startedAt,
    this.elapsedSeconds = 0,
    required this.currentPage,
    required this.startPage,
    required this.mistakes,
    this.finished = false,
  });

  int get mistakesCount => mistakes.length;

  Duration get elapsed => Duration(seconds: elapsedSeconds);

  SessionState copyWith({
    bool? isRunning,
    bool? isPaused,
    DateTime? startedAt,
    int? elapsedSeconds,
    int? currentPage,
    int? startPage,
    Set<int>? mistakes,
    bool? finished,
  }) {
    return SessionState(
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      startedAt: startedAt ?? this.startedAt,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      currentPage: currentPage ?? this.currentPage,
      startPage: startPage ?? this.startPage,
      mistakes: mistakes ?? this.mistakes,
      finished: finished ?? this.finished,
    );
  }
}

class SessionNotifier extends StateNotifier<SessionState> {
  Timer? _timer;

  SessionNotifier()
      : super(const SessionState(
          isRunning: false,
          isPaused: false,
          elapsedSeconds: 0,
          currentPage: 1,
          startPage: 1,
          mistakes: {},
        ));

  void _startTicker() {
    _stopTicker();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !state.isRunning || state.isPaused) return;
      state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
    });
  }

  void _stopTicker() {
    _timer?.cancel();
    _timer = null;
  }

  void start({required int page}) {
    _stopTicker();
    final safePage = page.clamp(1, 604).toInt();
    state = SessionState(
      isRunning: true,
      isPaused: false,
      startedAt: DateTime.now(),
      elapsedSeconds: 0,
      currentPage: safePage,
      startPage: safePage,
      mistakes: const {},
      finished: false,
    );
    _startTicker();
  }

  void togglePause() {
    if (!state.isRunning) return;
    if (state.isPaused) {
      state = state.copyWith(isPaused: false);
      _startTicker();
    } else {
      _stopTicker();
      state = state.copyWith(isPaused: true);
    }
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

  bool removeMistake(int ayahId) {
    if (!state.mistakes.contains(ayahId)) return false;
    final updatedMistakes = Set<int>.from(state.mistakes)..remove(ayahId);
    state = state.copyWith(mistakes: updatedMistakes);
    return true;
  }

  void finish() {
    _stopTicker();
    state = state.copyWith(isRunning: false, isPaused: false, finished: true);
  }

  void reset() {
    _stopTicker();
    state = const SessionState(
      isRunning: false,
      isPaused: false,
      elapsedSeconds: 0,
      currentPage: 1,
      startPage: 1,
      mistakes: {},
    );
  }

  void resetIfRunning() {
    if (state.isRunning) {
      reset();
    }
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}

final sessionProvider =
    StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier();
});