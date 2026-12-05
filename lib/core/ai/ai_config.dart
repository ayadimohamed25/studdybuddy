/// Configuration for Firebase AI Logic (Gemini Developer API).
///
/// The model name lives here and only here. Never hardcode it elsewhere.
abstract final class AiConfig {
  /// Checked on 2026-12-05 at https://firebase.google.com/docs/ai-logic/models:
  /// Stable, no shutdown date, "billing not required" (works on the Spark
  /// plan with the Gemini Developer API free tier).
  static const String model = 'gemini-3.8-flash';

  /// Notes shorter than this can't use AI tools (F3 AC2).
  static const int minNoteLength = 200;

  /// Max characters of note content sent to the model (matches the data model).
  static const int maxNoteChars = 20000;

  /// Number of multiple-choice questions in a quiz (F3 AC6).
  static const int quizSize = 5;

  /// Number of options per quiz question (F3 AC6).
  static const int quizOptionCount = 4;

  /// Number of cards in a flashcard deck (F3 AC9).
  static const int flashcardCount = 8;

  /// Summary length in bullet points (F3 AC3).
  static const int minSummaryBullets = 3;
  static const int maxSummaryBullets = 6;

  /// Max words on the back of a flashcard (F3 AC9), asked in the prompt.
  static const int maxFlashcardBackWords = 30;
}
