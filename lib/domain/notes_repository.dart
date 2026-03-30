import 'note.dart';

abstract class NotesRepository {
  /// Returns cached notes immediately if available, then refreshes from remote.
  Future<List<Note>> getNotes({bool forceRefresh = false});

  Future<Note?> getNoteById(String id);
}

class DataException implements Exception {
  final String message;
  DataException(this.message);
  @override
  String toString() => 'DataException: $message';
}
