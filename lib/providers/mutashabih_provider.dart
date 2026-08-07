import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/mutashabih_repository.dart';
import '../repositories/quran_repository.dart';

class MutashabihGroupData {
  final int id;
  final String? note;
  final String? title;
  final List<int> ayahIds;

  MutashabihGroupData({
    required this.id,
    this.note,
    this.title,
    required this.ayahIds,
  });
}

class MutashabihExamItem {
  final MutashabihGroupData group;
  final List<int> selectedSoras;
  final bool submitted;

  MutashabihExamItem({
    required this.group,
    this.selectedSoras = const [],
    this.submitted = false,
  });
}

class MutashabihatState {
  final List<MutashabihGroupData> groups;
  final bool isLoading;
  final bool examActive;
  final List<MutashabihExamItem> examItems;
  final int currentExamIndex;
  final int totalCorrectAnswers;
  final int totalSlots;
  final bool examFinished;

  const MutashabihatState({
    required this.groups,
    this.isLoading = false,
    this.examActive = false,
    this.examItems = const [],
    this.currentExamIndex = 0,
    this.totalCorrectAnswers = 0,
    this.totalSlots = 0,
    this.examFinished = false,
  });

  double get examPercentage {
    if (totalSlots == 0) return 0;
    return (totalCorrectAnswers / totalSlots) * 100;
  }

  MutashabihatState copyWith({
    List<MutashabihGroupData>? groups,
    bool? isLoading,
    bool? examActive,
    List<MutashabihExamItem>? examItems,
    int? currentExamIndex,
    int? totalCorrectAnswers,
    int? totalSlots,
    bool? examFinished,
  }) {
    return MutashabihatState(
      groups: groups ?? this.groups,
      isLoading: isLoading ?? this.isLoading,
      examActive: examActive ?? this.examActive,
      examItems: examItems ?? this.examItems,
      currentExamIndex: currentExamIndex ?? this.currentExamIndex,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      totalSlots: totalSlots ?? this.totalSlots,
      examFinished: examFinished ?? this.examFinished,
    );
  }
}

class MutashabihatNotifier extends StateNotifier<MutashabihatState> {
  final MutashabihRepository _repo = MutashabihRepository();
  final QuranRepository _quranRepo = QuranRepository();

  MutashabihatNotifier() : super(const MutashabihatState(groups: [], isLoading: true));

  Future<void> loadGroups() async {
    state = state.copyWith(isLoading: true);
    final groupsRaw = await _repo.getAllGroups();
    List<MutashabihGroupData> groups = [];
    for (final g in groupsRaw) {
      final items = await _repo.getGroupAyat(g['id']);
      groups.add(MutashabihGroupData(
        id: g['id'],
        note: g['note'],
        title: g['title'],
        ayahIds: items,
      ));
    }
    state = state.copyWith(groups: groups, isLoading: false);
  }

  Future<void> addGroup({
    String? note,
    String? title,
    required List<int> ayahIds,
  }) async {
    final groupId = await _repo.createGroup(note: note, title: title);
    for (final id in ayahIds) {
      await _repo.addAyahToGroup(groupId: groupId, ayahId: id);
    }
    await loadGroups();
  }

  Future<void> deleteGroup(int groupId) async {
    await _repo.deleteGroup(groupId);
    await loadGroups();
  }

  void startExam() {
    if (state.groups.isEmpty) return;
    final items = state.groups
        .map((g) => MutashabihExamItem(group: g, submitted: false))
        .toList();
    items.shuffle(Random());
    state = state.copyWith(
      examActive: true,
      examItems: items,
      currentExamIndex: 0,
      totalCorrectAnswers: 0,
      totalSlots: 0,
      examFinished: false,
    );
  }

  Future<void> submitAnswer(List<int> selectedSoras) async {
    if (!state.examActive || state.currentExamIndex >= state.examItems.length) return;

    final current = state.examItems[state.currentExamIndex];
    if (current.submitted) return;

    final updatedItem = MutashabihExamItem(
      group: current.group,
      selectedSoras: selectedSoras,
      submitted: true,
    );
    final updatedItems = List<MutashabihExamItem>.from(state.examItems);
    updatedItems[state.currentExamIndex] = updatedItem;

    final correctSorasForGroup = <int>[];
    for (final ayahId in current.group.ayahIds) {
      final ayah = await _quranRepo.getAyah(ayahId);
      if (ayah != null) {
        correctSorasForGroup.add(ayah.sora);
      }
    }

    int correctCount = 0;
    List<int> remainingCorrect = List.from(correctSorasForGroup);
    for (final selected in selectedSoras) {
      if (remainingCorrect.contains(selected)) {
        remainingCorrect.remove(selected);
        correctCount++;
      }
    }

    final newTotalCorrect = state.totalCorrectAnswers + correctCount;
    final newTotalSlots = state.totalSlots + correctSorasForGroup.length;

    state = state.copyWith(
      examItems: updatedItems,
      totalCorrectAnswers: newTotalCorrect,
      totalSlots: newTotalSlots,
    );

    nextExamQuestion();
  }

  void nextExamQuestion() {
    if (state.currentExamIndex + 1 >= state.examItems.length) {
      state = state.copyWith(examFinished: true, examActive: false);
    } else {
      state = state.copyWith(currentExamIndex: state.currentExamIndex + 1);
    }
  }

  void finishExam() {
    state = state.copyWith(examFinished: true, examActive: false);
  }

  void resetExam() {
    state = state.copyWith(
      examActive: false,
      examItems: [],
      currentExamIndex: 0,
      totalCorrectAnswers: 0,
      totalSlots: 0,
      examFinished: false,
    );
  }
}

final mutashabihatProvider = StateNotifierProvider<MutashabihatNotifier, MutashabihatState>((ref) {
  return MutashabihatNotifier();
});