import 'package:hive/hive.dart';

/// Simple Note model stored in Hive.
/// We implement a manual TypeAdapter so no build_runner needed.
class Note {
  final String title;
  final String content;
  final DateTime timestamp;

  Note({
    required this.title,
    required this.content,
    required this.timestamp,
  });
}

class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 0;

  @override
  Note read(BinaryReader reader) {
    final title = reader.readString();
    final content = reader.readString();
    final tsMillis = reader.readInt();
    return Note(
      title: title,
      content: content,
      timestamp: DateTime.fromMillisecondsSinceEpoch(tsMillis),
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer.writeString(obj.title);
    writer.writeString(obj.content);
    writer.writeInt(obj.timestamp.millisecondsSinceEpoch);
  }
}
