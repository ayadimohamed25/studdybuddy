import '../entities/note.dart';

/// Contract for the notes of one subject.
///
/// Implementations throw a `Failure` from `core/error/failure.dart`.
abstract interface class NotesRepository {
  /// Notes sorted by last edit, newest first. Updates live.
  Stream<List<Note>> watchNotes(String subjectId);

  /// Throws `NotFoundFailure` when the note no longer exists.
  Future<Note> getNote({required String subjectId, required String noteId});

  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  Future<void> deleteNote({required String subjectId, required String noteId});
}
