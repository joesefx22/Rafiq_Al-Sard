import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ayah.dart';
import '../repositories/mutashabih_repository.dart';
import '../repositories/quran_repository.dart';

class MutashabihGroupData {
  final int id;
  final String? note;
  final String? title;
  final List<int> ayahIds;
  final List<Ayah> ayat;

  const MutashabihGroupData({
    required this.id,
    this.note,
    this.title,
    required this.ayahIds,
    this.ayat = const [],
  });

  String get displayTitle {
    final trimmed = title?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : 'مجموعة $id';
  }

  bool get hasNote => note != null && note!.trim().isNotEmpty;
}

class MutashabihExamItem {
  final MutashabihGroupData group;
  final List<int> selectedSoras;
  final bool submitted;
  final List<int> correctSoras;
  final List<bool> slotResults;
  final List<int> missedSoras;

  const MutashabihExamItem({
    required this.group,
    this.selectedSoras = const [],
    this.submitted = false,
    this.correctSoras = const [],
    this.slotResults = const [],
    this.missedSoras = const [],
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
  final MutashabihRepository _repo;
  final QuranRepository _quranRepo;
  final Random _random;

  MutashabihatNotifier({
    MutashabihRepository? repository,
    QuranRepository? quranRepository,
    MutashabihatState? initialState,
    Random? random,
  })  : _repo = repository ?? MutashabihRepository(),
        _quranRepo = quranRepository ?? QuranRepository(),
        _random = random ?? Random(),
        super(
          initialState ??
              const MutashabihatState(groups: [], isLoading: true),
        );

  Future<void> loadGroups({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      state = state.copyWith(isLoading: true);
    }
    try {
      final groupsRaw = await _repo.getAllGroups();
      Map<int, List<Ayah>> ayatMap = {};
      try {
        ayatMap = await _repo.getAllGroupAyatMap();
      } catch (_) {
        ayatMap = {};
      }

      final List<MutashabihGroupData> groups = [];
      for (final g in groupsRaw) {
        final id = (g['id'] as num).toInt();
        final ayat = ayatMap[id] ?? const <Ayah>[];
        final ayahIds = ayat.isNotEmpty
            ? ayat.map((a) => a.id).toList()
            : await _repo.getGroupAyat(id);
        groups.add(
          MutashabihGroupData(
            id: id,
            note: g['note'] as String?,
            title: g['title'] as String?,
            ayahIds: ayahIds,
            ayat: ayat,
          ),
        );
      }
      if (!mounted) return;
      state = state.copyWith(groups: groups, isLoading: false);
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false);
    }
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

  Future<void> updateGroup({
    required int groupId,
    String? title,
    String? note,
    required List<int> ayahIds,
  }) async {
    await _repo.updateGroup(
      groupId: groupId,
      title: title,
      note: note,
      ayahIds: ayahIds,
    );
    await loadGroups();
  }

  Future<void> deleteGroup(int groupId) async {
    await _repo.deleteGroup(groupId);
    await loadGroups();
  }

  Future<void> clearAllGroups() async {
    state = state.copyWith(groups: []);
    await _repo.clearAllGroups();
    await loadGroups(silent: true);
  }

  void startExam() {
    if (state.groups.isEmpty) return;
    final items = state.groups
        .map((g) => MutashabihExamItem(group: g, submitted: false))
        .toList();
    items.shuffle(_random);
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
    if (!state.examActive || state.currentExamIndex >= state.examItems.length) {
      return;
    }

    final current = state.examItems[state.currentExamIndex];
    if (current.submitted) return;

    final correctSorasForGroup = <int>[];
    if (current.group.ayat.length == current.group.ayahIds.length &&
        current.group.ayat.isNotEmpty) {
      for (final ayah in current.group.ayat) {
        correctSorasForGroup.add(ayah.sora);
      }
    } else {
      for (final ayahId in current.group.ayahIds) {
        final ayah = await _quranRepo.getAyah(ayahId);
        if (ayah != null) {
          correctSorasForGroup.add(ayah.sora);
        }
      }
    }

    int correctCount = 0;
    final remainingCorrect = List<int>.from(correctSorasForGroup);
    final slotResults = <bool>[];
    for (final selected in selectedSoras) {
      if (selected > 0 && remainingCorrect.contains(selected)) {
        remainingCorrect.remove(selected);
        slotResults.add(true);
        correctCount++;
      } else {
        slotResults.add(false);
      }
    }

    final updatedItem = MutashabihExamItem(
      group: current.group,
      selectedSoras: List<int>.from(selectedSoras),
      submitted: true,
      correctSoras: correctSorasForGroup,
      slotResults: slotResults,
      missedSoras: remainingCorrect,
    );

    final updatedItems = List<MutashabihExamItem>.from(state.examItems);
    updatedItems[state.currentExamIndex] = updatedItem;

    final newTotalCorrect = state.totalCorrectAnswers + correctCount;
    final newTotalSlots = state.totalSlots + correctSorasForGroup.length;

    if (!mounted) return;
    state = state.copyWith(
      examItems: updatedItems,
      totalCorrectAnswers: newTotalCorrect,
      totalSlots: newTotalSlots,
    );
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

final mutashabihatProvider =
    StateNotifierProvider<MutashabihatNotifier, MutashabihatState>((ref) {
  return MutashabihatNotifier();
});
