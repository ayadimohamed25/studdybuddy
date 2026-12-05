import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';
import '../validation/study_rules.dart';

/// Generates a summary of [Note] and saves it on the note.
class SummarizeNote {
  const SummarizeNote(this._ai, this._notes);

  final StudyAiRepository _ai;
  final NotesRepository _notes;

  /// Returns the saved summary.
  Future<String> call(Note note) async {
    if (!StudyRules.canUseAi(note)) {
      throw const ValidationFailure(StudyRules.tooShortMessage);
    }
    final summary = await _ai.summarize(note);
    await _notes.updateSummary(
      noteId: note.id,
      subjectId: note.subjectId,
      summary: summary,
    );
    return summary;
  }
}
