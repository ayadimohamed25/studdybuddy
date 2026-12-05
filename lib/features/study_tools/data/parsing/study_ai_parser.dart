import 'dart:convert';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';

/// Parses and validates the model's JSON. Anything unexpected throws
/// [AiFailure]: a partial quiz or deck is never returned.
abstract final class StudyAiParser {
  static const String invalidMessage = "AI couldn't generate this. Try again.";

  /// `{"bullets": [...]}` → 3–6 bullet points, one per line.
  static String summary(String? text) {
    final bullets = _list(_object(text), 'bullets').map(_string).toList();
    if (bullets.length < AiConfig.minSummaryBullets ||
        bullets.length > AiConfig.maxSummaryBullets) {
      throw const AiFailure(invalidMessage);
    }
    return bullets
        .map((b) => b.replaceAll(RegExp(r'\s*\n\s*'), ' '))
        .join('\n');
  }

  /// `{"questions": [...]}` → exactly 5 valid questions.
  static List<QuizQuestion> quiz(String? text) {
    final items = _list(_object(text), 'questions');
    if (items.length != AiConfig.quizSize) {
      throw const AiFailure(invalidMessage);
    }
    return [for (final item in items) _question(item)];
  }

  /// `{"cards": [...]}` → exactly 8 valid cards.
  static List<Flashcard> flashcards(String? text) {
    final items = _list(_object(text), 'cards');
    if (items.length != AiConfig.flashcardCount) {
      throw const AiFailure(invalidMessage);
    }
    return [for (final item in items) _card(item)];
  }

  static Flashcard _card(Object? item) {
    if (item is! Map<String, Object?>) throw const AiFailure(invalidMessage);
    final back = _string(item['back']);
    // F3 AC9: the back is at most 30 words.
    if (back.split(RegExp(r'\s+')).length > AiConfig.maxFlashcardBackWords) {
      throw const AiFailure(invalidMessage);
    }
    return Flashcard(front: _string(item['front']), back: back);
  }

  static QuizQuestion _question(Object? item) {
    if (item is! Map<String, Object?>) throw const AiFailure(invalidMessage);
    final options = _list(item, 'options').map(_string).toList();
    final correctIndex = item['correctIndex'];
    // Options must all differ (ignoring case and spaces), or two could be
    // "correct".
    final distinct = options.map((o) => o.toLowerCase()).toSet();
    if (options.length != AiConfig.quizOptionCount ||
        distinct.length != options.length ||
        correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex >= AiConfig.quizOptionCount) {
      throw const AiFailure(invalidMessage);
    }
    return QuizQuestion(
      question: _string(item['question']),
      options: options,
      correctIndex: correctIndex,
      explanation: _string(item['explanation']),
    );
  }

  static Map<String, Object?> _object(String? text) {
    if (text == null) throw const AiFailure(invalidMessage);
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      // Falls through to the failure below.
    }
    throw const AiFailure(invalidMessage);
  }

  static List<Object?> _list(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is List<Object?>) return value;
    throw const AiFailure(invalidMessage);
  }

  static String _string(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw const AiFailure(invalidMessage);
  }
}
