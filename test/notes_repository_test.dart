import 'package:flutter_test/flutter_test.dart';

import 'package:hw_38/data/datasources/local_notes_datasource.dart';
import 'package:hw_38/data/datasources/remote_notes_datasource.dart';
import 'package:hw_38/data/notes_repository_impl.dart';
import 'package:hw_38/domain/note.dart';

void main() {
  test('normal data: returns converted notes and caches them', () async {
    final json =
        '[{"id":"1","title":"T1","content":"C1"},{"id":"2","title":"T2","content":"C2"}]';
    final local = LocalNotesDatasource();
    final remote = RemoteNotesDatasource(jsonPayload: json);
    final repo = NotesRepositoryImpl(
      local: local,
      remote: remote,
      strategy: FetchStrategy.remoteFirst,
    );

    final notes = await repo.getNotes();
    expect(notes.length, 2);
    expect(notes[0], Note(id: '1', title: 'T1', content: 'C1'));

    // ensure local has items
    final localAfter = await local.getAll();
    expect(localAfter.length, 2);
  });

  test(
    'empty data: remote returns empty list -> repository returns empty',
    () async {
      final json = '[]';
      final local = LocalNotesDatasource();
      final remote = RemoteNotesDatasource(jsonPayload: json);
      final repo = NotesRepositoryImpl(
        local: local,
        remote: remote,
        strategy: FetchStrategy.remoteFirst,
      );

      final notes = await repo.getNotes();
      expect(notes.length, 0);
    },
  );

  test(
    'invalid data: remote returns object -> throws FormatException',
    () async {
      final json = '{"bad":"payload"}';
      final local = LocalNotesDatasource();
      final remote = RemoteNotesDatasource(jsonPayload: json);
      final repo = NotesRepositoryImpl(
        local: local,
        remote: remote,
        strategy: FetchStrategy.remoteFirst,
      );

      expect(
        () async => await repo.getNotes(),
        throwsA(isA<FormatException>()),
      );
    },
  );
}
