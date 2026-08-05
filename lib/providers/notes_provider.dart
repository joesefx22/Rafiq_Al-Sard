import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';

class NotesState {
  final List<Note> notes;
  final bool isLoading;

  const NotesState({required this.notes, this.isLoading = false});

  NotesState copyWith({List<Note>? notes, bool? isLoading}) {
    return NotesState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotesNotifier extends StateNotifier<NotesState> {
  final NoteRepository _repo = NoteRepository();

  NotesNotifier() : super(const NotesState(notes: [], isLoading: true));

  Future<void> loadNotes() async {
    state = state.copyWith(isLoading: true);
    final list = await _repo.getAllNotes();
    state = state.copyWith(notes: list, isLoading: false);
  }

  Future<void> saveNote({required int ayahId, required String content}) async {
    await _repo.saveNote(ayahId: ayahId, content: content);
    await loadNotes();
  }

  Future<void> deleteNote(int ayahId) async {
    await _repo.deleteNote(ayahId);
    await loadNotes();
  }

  Note? getNoteByAyahId(int ayahId) {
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