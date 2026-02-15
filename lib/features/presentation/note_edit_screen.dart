import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../application/notes_notifier.dart';
import '../../../core/utils/debounce.dart';
import '../../data/models/note_model.dart';

class NoteEditScreen extends ConsumerStatefulWidget {
  final Note? note;
  const NoteEditScreen({this.note, super.key});

  @override
  ConsumerState<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends ConsumerState<NoteEditScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  bool _isNew = true;
  late Note _current;

  @override
  void initState() {
    super.initState();
    _isNew = widget.note == null;
    _current =
        widget.note ??
        Note(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: '',
          content: '',
        );
    _titleController = TextEditingController(text: _current.title);
    _contentController = TextEditingController(text: _current.content);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_isNew) {
      Navigator.of(context).pop();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('Note will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notesListProvider.notifier).deleteNote(_current.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _saveIfNeeded() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    final isEmpty = title.isEmpty && content.isEmpty;

    if (_isNew) {
      if (isEmpty) return;

      final newNote = _current.copyWith(
        title: title,
        content: content,
        updatedAt: DateTime.now(),
      );

      await ref.read(notesListProvider.notifier).addNote(newNote);
      return;
    }

    final unchanged = title == _current.title && content == _current.content;

    if (unchanged) return;

    final updated = _current.copyWith(
      title: title,
      content: content,
      updatedAt: DateTime.now(),
    );

    await ref.read(notesListProvider.notifier).updateNote(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updated = DateFormat.yMMMd().add_Hm().format(_current.updatedAt);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await _saveIfNeeded();

        if (mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? 'New Note' : 'Edit Note'),
          actions: [
            IconButton(
              tooltip: _current.pinned ? 'Unpin' : 'Pin',
              icon: Icon(
                _current.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
              onPressed: () async {
                if (_isNew) return;
                final updated = _current.copyWith(pinned: !_current.pinned);
                _current = updated;
                await ref.read(notesListProvider.notifier).updateNote(updated);
                setState(() {});
              },
            ),
            IconButton(icon: const Icon(Icons.delete), onPressed: _delete),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Title',
                  border: InputBorder.none,
                ),
                style: theme.textTheme.titleLarge,
              ),
              Expanded(
                child: TextField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    hintText: 'Write note here...',
                    border: InputBorder.none,
                  ),
                  maxLines: null,
                  expands: true,
                  keyboardType: TextInputType.multiline,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Last updated: $updated',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
