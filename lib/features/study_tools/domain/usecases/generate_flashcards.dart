import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';
import '../validation/study_rules.dart';

/// Generates an 8-card flashcard deck about a note. Not saved (F3 v1).
class GenerateFlashcards {
  const GenerateFlashcards(this._ai);

  final StudyAiRepository _ai;

  Future<List<Flashcard>> call(Note note) {
    if (!StudyRules.canUseAi(note)) {
      throw const ValidationFailure(StudyRules.tooShortMessage);
    }
    return _ai.generateFlashcards(note);
  }
}
