import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/firebase_service.dart';

class EditNoteScreen extends StatefulWidget {
  final Note? note;
  const EditNoteScreen({super.key, this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _service = FirebaseService();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleCtrl.text = widget.note!.title;
      _contentCtrl.text = widget.note!.content;
    }
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty && _contentCtrl.text.trim().isEmpty) {
      Navigator.pop(context);
      return;
    }

    final now = DateTime.now();

    if (widget.note == null) {
      await _service.addNote(
        Note(
          id: '',
          title: _titleCtrl.text,
          content: _contentCtrl.text,
          createdAt: now,
        ),
      );
    } else {
      await _service.updateNote(
        Note(
          id: widget.note!.id,
          title: _titleCtrl.text,
          content: _contentCtrl.text,
          createdAt: widget.note!.createdAt,
        ),
      );
    }

    if (mounted) Navigator.pop(context); // сразу на главную
  }

  Future<void> _delete() async {
    if (widget.note == null) return;
    await _service.deleteNote(widget.note!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать' : 'Новая заметка'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: 'Заголовок...',
                border: InputBorder.none,
              ),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _contentCtrl,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Текст заметки...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _save,
        label: const Text('Сохранить'),
        icon: const Icon(Icons.check),
      ),
    );
  }
}
