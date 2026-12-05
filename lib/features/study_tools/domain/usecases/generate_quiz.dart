import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';
import '../validation/study_rules.dart';

/// Generates a 5-question quiz about a note. Not saved (F3 v1).
class GenerateQuiz {
  const GenerateQuiz(this._ai);

  final StudyAiRepository _ai;

  Future<List<QuizQuestion>> call(Note note) {
    if (!StudyRules.canUseAi(note)) {
      throw const ValidationFailure(StudyRules.tooShortMessage);
    }
    return _ai.generateQuiz(note);
  }
}
