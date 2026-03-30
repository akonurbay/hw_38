import '../models/note_dto.dart';

class LocalNotesDatasource {
  final Map<String, NoteDto> _store = {};

  Future<void> saveAll(List<NoteDto> dtos) async {
    for (var d in dtos) {
      if (d.id != null) _store[d.id!] = d;
    }
  }

  Future<List<NoteDto>> getAll() async => _store.values.toList();

  Future<NoteDto?> getById(String id) async => _store[id];

  Future<void> clear() async => _store.clear();
}
