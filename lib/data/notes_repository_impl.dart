import '../domain/note.dart';
import '../domain/notes_repository.dart';
import 'adapters/note_adapter.dart';
import 'datasources/local_notes_datasource.dart';
import 'datasources/remote_notes_datasource.dart';

enum FetchStrategy { localFirst, remoteFirst }

class NotesRepositoryImpl implements NotesRepository {
  final LocalNotesDatasource local;
  final RemoteNotesDatasource remote;
  final FetchStrategy strategy;

  List<Note>? _cache;

  NotesRepositoryImpl({
    required this.local,
    required this.remote,
    this.strategy = FetchStrategy.localFirst,
  });

  @override
  Future<List<Note>> getNotes({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) return _cache!;

    if (strategy == FetchStrategy.localFirst) {
      final localDtos = await local.getAll();
      final localNotes = localDtos
          .map((d) => NoteAdapter.fromDto(d))
          .whereType<Note>()
          .toList();
      if (localNotes.isNotEmpty) {
        _cache = localNotes;
        // refresh in background
        _refreshFromRemote();
        return localNotes;
      }
      // fallback to remote
      final remoteDtos = await remote.fetchAll();
      final remoteNotes = remoteDtos
          .map((d) => NoteAdapter.fromDto(d))
          .whereType<Note>()
          .toList();
      await local.saveAll(remoteDtos);
      _cache = remoteNotes;
      return remoteNotes;
    } else {
      // remoteFirst
      final remoteDtos = await remote.fetchAll();
      final remoteNotes = remoteDtos
          .map((d) => NoteAdapter.fromDto(d))
          .whereType<Note>()
          .toList();
      await local.saveAll(remoteDtos);
      _cache = remoteNotes;
      return remoteNotes;
    }
  }

  Future<void> _refreshFromRemote() async {
    try {
      final remoteDtos = await remote.fetchAll();
      final remoteNotes = remoteDtos
          .map((d) => NoteAdapter.fromDto(d))
          .whereType<Note>()
          .toList();
      await local.saveAll(remoteDtos);
      _cache = remoteNotes;
    } catch (_) {
      // ignore refresh errors
    }
  }

  @override
  Future<Note?> getNoteById(String id) async {
    if (_cache != null) {
      for (var e in _cache!) {
        if (e.id == id) return e;
      }
    }

    final localDto = await local.getById(id);
    if (localDto != null) {
      final note = NoteAdapter.fromDto(localDto);
      if (note != null) return note;
    }

    final remoteDto = await remote.fetchById(id);
    if (remoteDto != null) {
      final note = NoteAdapter.fromDto(remoteDto);
      if (note != null) {
        await local.saveAll([remoteDto]);
        return note;
      }
    }

    return null;
  }
}
