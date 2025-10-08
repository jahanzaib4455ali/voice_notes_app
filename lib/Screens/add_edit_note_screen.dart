import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/note_model.dart';
import '../providers/notes_provider.dart';

class AddEditNoteScreen extends StatefulWidget {
  final bool isEditing;
  final int? existingKey;
  final Note? existingNote;

  const AddEditNoteScreen({
    super.key,
    this.isEditing = false,
    this.existingKey,
    this.existingNote,
  });

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();

  late stt.SpeechToText _speech;
  bool _speechAvailable = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
    if (widget.isEditing && widget.existingNote != null) {
      _titleCtrl.text = widget.existingNote!.title;
      _contentCtrl.text = widget.existingNote!.content;
    }
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        // status updates e.g., "listening", "notListening"
        if (status == 'notListening') {
          setState(() {
            _isListening = false;
          });
        }
      },
      onError: (error) {
        // ignore for now; you can show a snackbar
      },
    );
    setState(() {
      _speechAvailable = available;
    });
  }

  void _startListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech not available on this device')),
      );
      return;
    }
    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        setState(() {
          _contentCtrl.text = result.recognizedWords;
          // move cursor to end
          _contentCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _contentCtrl.text.length));
        });
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      localeId: null, // device default
      onSoundLevelChange: null,
      cancelOnError: true,
    );
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (content.isEmpty && title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a title or some text')),
      );
      return;
    }

    final finalTitle = title.isNotEmpty
        ? title
        : (content.length <= 30 ? content : content.substring(0, 30) + '...');

    final note = Note(
      title: finalTitle,
      content: content,
      timestamp: DateTime.now(),
    );

    final prov = Provider.of<NotesProvider>(context, listen: false);

    if (widget.isEditing && widget.existingKey != null) {
      await prov.updateNote(widget.existingKey!, note);
    } else {
      await prov.addNote(note);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final micColor = _isListening ? Colors.redAccent : Colors.purple;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Note' : 'Add Note'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _saveNote,
            icon: const Icon(Icons.save),
            tooltip: 'Save',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Title (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: _contentCtrl,
              keyboardType: TextInputType.multiline,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                labelText: 'Note content (you can speak by holding mic)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onLongPressStart: (_) {
                  _startListening();
                },
                onLongPressEnd: (_) {
                  _stopListening();
                },
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: micColor,
                  child: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(_speechAvailable ? (_isListening ? 'Listening...' : 'Hold to speak') : 'Speech unavailable'),
              const SizedBox(width: 8),
            ],
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
