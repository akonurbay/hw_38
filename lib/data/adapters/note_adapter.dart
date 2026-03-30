import '../../domain/note.dart';
import '../models/note_dto.dart';

class NoteAdapter {
  static Note? fromDto(NoteDto dto) {
    if (dto.id == null || dto.title == null || dto.content == null) return null;
    return Note(id: dto.id!, title: dto.title!, content: dto.content!);
  }

  static NoteDto toDto(Note note) =>
      NoteDto(id: note.id, title: note.title, content: note.content);
}
