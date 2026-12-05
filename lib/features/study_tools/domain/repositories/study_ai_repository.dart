import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Generates study material from a note with AI.
///
/// Implementations send only the note's title and content to the model, and
/// throw `AiFailure` when generation fails or the response is not valid.
abstract interface class StudyAiRepository {
  /// 3–6 bullet points, one per line, in the note's language.
  Future<String> summarize(Note note);

  /// Exactly 5 questions with 4 options each.
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Exactly 8 cards.
  Future<List<Flashcard>> generateFlashcards(Note note);
}
