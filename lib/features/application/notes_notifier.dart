import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../data/models/note_model.dart';
import '../../data/repositories/note_repository.dart';

// Providers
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
    _load();
  }

  void _load() {
    state = _repo.getAll();
  }

  void refresh() {
    _load();
  }

  Future<void> addNote(Note note) async {
    await _repo.add(note);
    _load();
  }

  Future<void> updateNote(Note note) async {
    await _repo.update(note);
    _load();
  }

  Future<void> deleteNote(String id) async {
    await _repo.delete(id);
    _load();
  }

  Future<void> togglePin(String id) async {
    await _repo.togglePin(id);
    _load();
  }

  void search(String query) {
    state = _repo.search(query);
  }
}
