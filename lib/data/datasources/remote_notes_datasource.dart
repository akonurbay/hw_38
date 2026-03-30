import 'dart:convert';

import '../models/note_dto.dart';

class RemoteNotesDatasource {
  /// Simulates fetching JSON from an API.
  final String jsonPayload;

  RemoteNotesDatasource({required this.jsonPayload});

  Future<List<NoteDto>> fetchAll() async {
    await Future.delayed(Duration(milliseconds: 50));
    final raw = jsonDecode(jsonPayload);
    if (raw is! List) throw FormatException('Expected list');
    return raw
        .map<NoteDto>((e) => NoteDto.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<NoteDto?> fetchById(String id) async {
    final list = await fetchAll();
    for (var e in list) {
      if (e.id == id) return e;
    }
    return null;
  }
}
