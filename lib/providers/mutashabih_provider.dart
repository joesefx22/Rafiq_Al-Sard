import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mutashabih_group.dart';
import '../models/mutashabih_item.dart';
import '../repositories/mutashabih_repository.dart';
import '../repositories/quran_repository.dart';

class MutashabihGroupData {
  final int id;
  final String? note;
  final List<int> ayahIds;

  MutashabihGroupData({required this.id, this.note, required this.ayahIds});
}

class MutashabihExamItem {
  final MutashabihGroupData group;
  final List<int> selectedSoras; // اختيارات المستخدم (أرقام السور)

  MutashabihExamItem({required this.group, this.selectedSoras = const []});
}

class MutashabihatState {
  final List<MutashabihGroupData> groups;
  final bool isLoading;
  final bool examActive;
  final List<MutashabihExamItem> examItems;
  final int currentExamIndex;
  final int totalCorrectAnswers;
  final int totalSlots; // إجمالي المواضع المطلوبة في كل الأسئلة المحلولة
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
        ayahIds: items,
      ));
    }
    state = state.copyWith(groups: groups, isLoading: false);
  }

  Future<void> addGroup({String? note, required List<int> ayahIds}) async {
    final groupId = await _repo.createGroup(note: note);
    for (final id in ayahIds) {
      await _repo.addAyahToGroup(groupId: groupId, ayahId: id);
    }
    await loadGroups();
  }

  Future<void> deleteGroup(int groupId) async {
    await _repo.deleteGroup(groupId);
    await loadGroups();
  }

  // ============ اختبار المتشابهات ============
  void startExam() {
    if (state.groups.isEmpty) return;
    final items = state.groups.map((g) => MutashabihExamItem(group: g)).toList();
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
    final updatedItem = MutashabihExamItem(group: current.group, selectedSoras: selectedSoras);
    final updatedItems = List<MutashabihExamItem>.from(state.examItems);
    updatedItems[state.currentExamIndex] = updatedItem;

    // حساب عدد الإجابات الصحيحة لهذه المجموعة
    final correctSorasForGroup = <int>[];
    for (final ayahId in current.group.ayahIds) {
      final ayah = await _quranRepo.getAyah(ayahId);
      if (ayah != null) {
        correctSorasForGroup.add(ayah.sora);
      }
    }

    int correctCount = 0;
    // نقارن كل اختيار مع قائمة السور الصحيحة، مع إمكانية تكرار السورة
    // نعمل نسخة من القائمة الصحيحة ونحذف منها عند المطابقة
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

  double get examPercentage {
    if (state.totalSlots == 0) return 0;
    return (state.totalCorrectAnswers / state.totalSlots) * 100;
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