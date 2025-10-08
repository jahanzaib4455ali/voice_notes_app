import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/note_model.dart';
import 'package:intl/intl.dart';

class NoteItem {
  final int key;
  final Note note;
  NoteItem(this.key, this.note);
}

class NotesProvider extends ChangeNotifier {
  final Box<Note> box;
  List<NoteItem> _items = [];
  String _query = '';

  NotesProvider(this.box) {
    loadNotes();
  }

  void loadNotes() {
    final map = box.toMap();
    _items = map.entries
        .map((e) => NoteItem(e.key as int, e.value as Note))
        .toList();
    notifyListeners();
  }

  List<NoteItem> get notes {
    if (_query.isEmpty) {
      return _items.reversed.toList();
    }
    final q = _query.toLowerCase();
    return _items.where((it) {
      final t = it.note.title.toLowerCase();
      final c = it.note.content.toLowerCase();
      final d = DateFormat('yyyy-MM-dd').format(it.note.timestamp);
      return t.contains(q) || c.contains(q) || d.contains(q);
    }).toList().reversed.toList();
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  Future<int> addNote(Note note) async {
    final key = await box.add(note);
    loadNotes();
    return key as int;
  }

  Future<void> updateNote(int key, Note note) async {
    await box.put(key, note);
    loadNotes();
  }

  Future<void> deleteNote(int key) async {
    await box.delete(key);
    loadNotes();
  }
}
