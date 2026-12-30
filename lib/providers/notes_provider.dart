import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../repositories/quran_repository.dart';

class NotesState {
  final List<NoteWithAyah> notes;
  final bool isLoading;

  const NotesState({required this.notes, this.isLoading = false});

  NotesState copyWith({List<NoteWithAyah>? notes, bool? isLoading}) {
    return NotesState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotesNotifier extends StateNotifier<NotesState> {
  final NoteRepository _repo;

  NotesNotifier({
    NoteRepository? repository,
    NotesState? initialState,
  })  : _repo = repository ?? NoteRepository(),
        super(initialState ?? const NotesState(notes: [], isLoading: true));

  Future<void> loadNotes({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      state = state.copyWith(isLoading: true);
    }
    try {
      final list = await _repo.getNotesWithAyah();
      if (!mounted) return;
      state = state.copyWith(notes: list, isLoading: false);
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> saveNote({required int ayahId, required String content}) async {
    final now = DateTime.now();
    final updatedNotes = List<NoteWithAyah>.from(state.notes);
    final index = updatedNotes.indexWhere((n) => n.ayahId == ayahId);
    if (index != -1) {
      final existing = updatedNotes.removeAt(index);
      updatedNotes.insert(
        0,
        existing.copyWith(content: content, updatedAt: now),
      );
    } else {
      final cached = QuranRepository().getCachedAyah(ayahId);
      updatedNotes.insert(
        0,
        NoteWithAyah(
          ayahId: ayahId,
          content: content,
          updatedAt: now,
          soraName: cached?.soraName ?? '',
          ayaNo: cached?.ayaNo ?? 0,
          ayaText: cached?.ayaText ?? '',
          page: cached?.page ?? 1,
          jozz: cached?.jozz ?? 1,
          sora: cached?.sora,
        ),
      );
    }
    state = state.copyWith(notes: updatedNotes);

    await _repo.saveNote(ayahId: ayahId, content: content);
    await loadNotes(silent: true);
  }

  Future<void> deleteNote(int ayahId) async {
    final updatedNotes = state.notes.where((n) => n.ayahId != ayahId).toList();
    state = state.copyWith(notes: updatedNotes);

    await _repo.deleteNote(ayahId);
    await loadNotes(silent: true);
  }

  NoteWithAyah? getNoteByAyahId(int ayahId) {
    try {
      return state.notes.firstWhere((n) => n.ayahId == ayahId);
    } catch (_) {
      return null;
    }
  }
}

final notesProvider = StateNotifierProvider<NotesNotifier, NotesState>((ref) {
  return NotesNotifier();
});