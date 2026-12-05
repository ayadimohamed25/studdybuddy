import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../parsing/study_ai_parser.dart';
import '../study_prompts.dart';

/// Generates study material with Gemini through Firebase AI Logic
/// (Gemini Developer API backend, protected by App Check).
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._ai);

  final FirebaseAI _ai;

  static const String busyMessage = 'AI is busy right now. Try again later.';

  static final Schema _summarySchema = Schema.object(
    properties: {
      'bullets': Schema.array(
        items: Schema.string(),
        minItems: AiConfig.minSummaryBullets,
        maxItems: AiConfig.maxSummaryBullets,
      ),
    },
  );

  static final Schema _quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        minItems: AiConfig.quizSize,
        maxItems: AiConfig.quizSize,
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(
              items: Schema.string(),
              minItems: AiConfig.quizOptionCount,
              maxItems: AiConfig.quizOptionCount,
            ),
            'correctIndex': Schema.integer(
              minimum: 0,
              maximum: AiConfig.quizOptionCount - 1,
            ),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema _flashcardsSchema = Schema.object(
    properties: {
      'cards': Schema.array(
        minItems: AiConfig.flashcardCount,
        maxItems: AiConfig.flashcardCount,
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );

  @override
  Future<String> summarize(Note note) async => StudyAiParser.summary(
    await _generate(
      StudyPrompts.summary(title: note.title, content: note.content),
      _summarySchema,
    ),
  );

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async =>
      StudyAiParser.quiz(
        await _generate(
          StudyPrompts.quiz(title: note.title, content: note.content),
          _quizSchema,
        ),
      );

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async =>
      StudyAiParser.flashcards(
        await _generate(
          StudyPrompts.flashcards(title: note.title, content: note.content),
          _flashcardsSchema,
        ),
      );

  /// Sends [prompt] (built from the title and content only) and returns the
  /// JSON text. Every error becomes an [AiFailure]: the app never crashes.
  Future<String?> _generate(String prompt, Schema schema) async {
    final model = _ai.generativeModel(
      model: AiConfig.model,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: schema,
        // Summaries and quizzes are simple tasks: low thinking keeps them
        // fast and light on the free-tier quota.
        thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.low),
      ),
    );
    try {
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text;
    } on QuotaExceeded {
      throw const AiFailure(busyMessage);
    } on ServerException {
      throw const AiFailure(busyMessage);
    } on Exception {
      // Blocked responses, App Check / network errors, unknown model, ...
      // Errors (programming bugs) are not caught: they must surface.
      throw const AiFailure(StudyAiParser.invalidMessage);
    }
  }
}
