/// Configuration for Firebase AI Logic (Gemini).
///
/// The model name lives here and only here. Never hardcode it elsewhere.
abstract final class AiConfig {
  // TODO(developer): set the Gemini model name after checking it on the
  // Firebase AI Logic models page. Do not fill this in from memory.
  static const String model = '';

  /// Max characters of note content sent to the model (matches the data model).
  static const int maxNoteChars = 20000;

  /// Number of multiple-choice questions in a quiz (docs/product/overview.md).
  static const int quizQuestionCount = 5;

  /// Number of cards in a flashcard deck (docs/product/overview.md).
  static const int flashcardCount = 8;
}
