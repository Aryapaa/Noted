import 'package:hive/hive.dart';
import '../models/note_model.dart';

class NoteRepository {
  final Box<Note> _box;

  NoteRepository(this._box);

  List<Note> getAll() {
    final items = _box.values.toList();
    items.sort(_noteComparator);
    return items;
  }

  Note? getById(String id) {
    return _box.values.firstWhere(
      (n) => n.id == id,
      orElse: () => null as Note,
    );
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

  List<Note> search(String query) {
    if (query.isEmpty) return getAll();
    final q = query.toLowerCase();
    final results = _box.values.where((n) {
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q);
    }).toList();
    results.sort(_noteComparator);
    return results;
  }

  Future<void> togglePin(String id) async {
    final note = _box.get(id);
    if (note == null) return;
    final updated = note.copyWith(pinned: !note.pinned);
    await _box.put(id, updated);
  }

  static int _noteComparator(Note a, Note b) {
    // pinned first, then updatedAt desc
    if (a.pinned && !b.pinned) return -1;
    if (!a.pinned && b.pinned) return 1;
    return b.updatedAt.compareTo(a.updatedAt);
  }
}
