import '../entities/subject.dart';

/// Contract for the signed-in user's subjects.
///
/// Implementations throw a `Failure` from `core/error/failure.dart`.
abstract interface class SubjectsRepository {
  /// Subjects sorted by creation date, oldest first. Updates live.
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String subjectId, required String name});

  /// Deletes the subject and all its notes. Needs a connection: offline it
  /// throws `NetworkFailure('Go online to delete a subject')`.
  Future<void> deleteSubject(String subjectId);

  /// Number of notes in the subject, for the delete confirmation.
  Future<int> countNotes(String subjectId);
}
