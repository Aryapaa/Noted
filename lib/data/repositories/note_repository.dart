import 'package:hive/hive.dart';
import '../models/note_model.dart';

class NoteRepository {
  final Box<Note> _box;

  NoteRepository(this._box);

  List<Note> getAll() {
    final items = _box.values.toList();
    items.sort(noteComparator);
    return items;
  }

  Note? getById(String id) {
    return _box.get(id);
  }

  Future<void> add(Note note) async {
    await _box.put(note.id, note);
  }

  Future<void> update(Note note) async {
    await _box.put(note.id, note);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> togglePin(String id) async {
    final note = _box.get(id);
    if (note == null) return;
    final updated = note.copyWith(pinned: !note.pinned);
    await _box.put(id, updated);
  }

  static int noteComparator(Note a, Note b) {
    if (a.pinned && !b.pinned) return -1;
    if (!a.pinned && b.pinned) return 1;
    return b.updatedAt.compareTo(a.updatedAt);
  }
}
