import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionState {
  final bool isRunning;
  final DateTime? startedAt;
  final Duration duration;
  final int currentPage;
  final int startPage;
  final Set<int> mistakes; // ayahIds that have been marked in this session
  final bool finished;

  const SessionState({
    required this.isRunning,
    this.startedAt,
    required this.duration,
    required this.currentPage,
    required this.startPage,
    required this.mistakes,
    this.finished = false,
  });

  int get mistakesCount => mistakes.length;

  SessionState copyWith({
    bool? isRunning,
    DateTime? startedAt,
    Duration? duration,
    int? currentPage,
    int? startPage,
    Set<int>? mistakes,
    bool? finished,
  }) {
    return SessionState(
      isRunning: isRunning ?? this.isRunning,
      startedAt: startedAt ?? this.startedAt,
      duration: duration ?? this.duration,
      currentPage: currentPage ?? this.currentPage,
      startPage: startPage ?? this.startPage,
      mistakes: mistakes ?? this.mistakes,
      finished: finished ?? this.finished,
    );
  }
}

class SessionNotifier extends StateNotifier<SessionState> {
  Timer? _timer;

  SessionNotifier() : super(const SessionState(
    isRunning: false,
    duration: Duration.zero,
    currentPage: 1,
    startPage: 1,
    mistakes: {},
  ));

  void start({required int page}) {
    _timer?.cancel();
    state = SessionState(
      isRunning: true,
      startedAt: DateTime.now(),
      duration: Duration.zero,
      currentPage: page,
      startPage: page,
      mistakes: {},
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isRunning) {
        state = state.copyWith(
          duration: state.duration + const Duration(seconds: 1),
        );
      }
    });
  }

  void changePage(int page) {
    if (page < 1 || page > 604) return; // منع الخروج عن النطاق
    if (!state.isRunning) return;
    state = state.copyWith(currentPage: page);
  }

  void addMistake(int ayahId) {
    if (!state.isRunning) return;
    if (state.mistakes.contains(ayahId)) return; // لا تكرار داخل الجلسة
    final updatedMistakes = Set<int>.from(state.mistakes)..add(ayahId);
    state = state.copyWith(mistakes: updatedMistakes);
  }

  void finish() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false, finished: true);
  }

  void reset() {
    _timer?.cancel();
    state = const SessionState(
      isRunning: false,
      duration: Duration.zero,
      currentPage: 1,
      startPage: 1,
      mistakes: {},
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final sessionProvider = StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier();
});