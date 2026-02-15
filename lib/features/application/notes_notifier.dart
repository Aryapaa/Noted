import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../data/models/note_model.dart';
import '../../data/repositories/note_repository.dart';

final notesBoxProvider = Provider<Box<Note>>((ref) {
  return Hive.box<Note>('notesBox');
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final box = ref.watch(notesBoxProvider);
  return NoteRepository(box);
});

final notesListProvider =
    StateNotifierProvider<NotesNotifier, List<Note>>((ref) {
  final repo = ref.watch(noteRepositoryProvider);
  return NotesNotifier(repo);
});

class NotesNotifier extends StateNotifier<List<Note>> {
  final NoteRepository _repo;

  NotesNotifier(this._repo) : super([]) {
    _initialize();
  }

  void _initialize() {
    state = _repo.getAll();
  }

  Future<void> addNote(Note note) async {
    await _repo.add(note);
    state = [...state, note]..sort(NoteRepository.noteComparator);
  }

  Future<void> updateNote(Note note) async {
    await _repo.update(note);
    state = state
        .map((n) => n.id == note.id ? note : n)
        .toList()
      ..sort(NoteRepository.noteComparator);
  }

  Future<void> deleteNote(String id) async {
    await _repo.delete(id);
    state = state.where((n) => n.id != id).toList();
  }

  Future<void> togglePin(String id) async {
    await _repo.togglePin(id);
    final updated = _repo.getById(id);
    if (updated == null) return;
    state = state
        .map((n) => n.id == id ? updated : n)
        .toList()
      ..sort(NoteRepository.noteComparator);
  }

  void search(String query) {
    if (query.isEmpty) {
      state = _repo.getAll();
    } else {
      final q = query.toLowerCase();
      state = state.where((n) {
        return n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q);
      }).toList();
    }
  }
}
