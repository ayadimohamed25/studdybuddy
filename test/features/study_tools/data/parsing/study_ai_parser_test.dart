import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/study_tools/data/parsing/study_ai_parser.dart';
import 'package:studdybuddy/features/study_tools/domain/entities/quiz_question.dart';

Map<String, Object?> _question(
  int i, {
  Object? correctIndex,
  int options = 4,
}) => {
  'question': 'Q$i?',
  'options': [for (var o = 0; o < options; o++) 'Option $o'],
  'correctIndex': correctIndex ?? 1,
  'explanation': 'Because $i.',
};

String _quiz(List<Map<String, Object?>> questions) =>
    jsonEncode({'questions': questions});

String _cards(int count) => jsonEncode({
  'cards': [
    for (var i = 0; i < count; i++) {'front': 'F$i', 'back': 'B$i'},
  ],
});

final _throwsAi = throwsA(isA<AiFailure>());

void main() {
  group('quiz', () {
    test('valid JSON gives 5 questions', () {
      final quiz = StudyAiParser.quiz(
        _quiz([for (var i = 0; i < 5; i++) _question(i)]),
      );

      expect(quiz, hasLength(5));
      expect(
        quiz.first,
        const QuizQuestion(
          question: 'Q0?',
          options: ['Option 0', 'Option 1', 'Option 2', 'Option 3'],
          correctIndex: 1,
          explanation: 'Because 0.',
        ),
      );
    });

    test('invalid JSON throws AiFailure', () {
      expect(() => StudyAiParser.quiz('{"questions": ['), _throwsAi);
    });

    test('null text throws AiFailure', () {
      expect(() => StudyAiParser.quiz(null), _throwsAi);
    });

    test('4 questions throws AiFailure', () {
      expect(
        () => StudyAiParser.quiz(
          _quiz([for (var i = 0; i < 4; i++) _question(i)]),
        ),
        _throwsAi,
      );
    });

    test('a question with 3 options throws AiFailure', () {
      expect(
        () => StudyAiParser.quiz(
          _quiz([
            for (var i = 0; i < 4; i++) _question(i),
            _question(4, options: 3),
          ]),
        ),
        _throwsAi,
      );
    });

    for (final index in <Object>[-1, 4, '1', 1.5]) {
      test('correctIndex $index throws AiFailure', () {
        expect(
          () => StudyAiParser.quiz(
            _quiz([
              for (var i = 0; i < 4; i++) _question(i),
              _question(4, correctIndex: index),
            ]),
          ),
          _throwsAi,
        );
      });
    }

    test('an empty explanation throws AiFailure', () {
      expect(
        () => StudyAiParser.quiz(
          _quiz([
            for (var i = 0; i < 4; i++) _question(i),
            {..._question(4), 'explanation': ' '},
          ]),
        ),
        _throwsAi,
      );
    });

    test('a question with duplicate options throws AiFailure', () {
      expect(
        () => StudyAiParser.quiz(
          _quiz([
            for (var i = 0; i < 4; i++) _question(i),
            {
              ..._question(4),
              'options': ['Paris', 'Rome', 'paris ', 'Berlin'],
            },
          ]),
        ),
        _throwsAi,
      );
    });
  });

  group('flashcards', () {
    test('valid JSON gives 8 cards', () {
      final cards = StudyAiParser.flashcards(_cards(8));

      expect(cards, hasLength(8));
      expect(cards.last.front, 'F7');
      expect(cards.last.back, 'B7');
    });

    test('7 cards throws AiFailure', () {
      expect(() => StudyAiParser.flashcards(_cards(7)), _throwsAi);
    });

    String deckWithBack(String back) => jsonEncode({
      'cards': [
        for (var i = 0; i < 7; i++) {'front': 'F$i', 'back': 'B$i'},
        {'front': 'F7', 'back': back},
      ],
    });

    test('a back of exactly 30 words is accepted', () {
      final back = List.filled(30, 'word').join(' ');

      expect(StudyAiParser.flashcards(deckWithBack(back)).last.back, back);
    });

    test('a back over 30 words throws AiFailure', () {
      final back = List.filled(31, 'word').join(' ');

      expect(() => StudyAiParser.flashcards(deckWithBack(back)), _throwsAi);
    });

    test('a missing back throws AiFailure', () {
      expect(
        () => StudyAiParser.flashcards(
          jsonEncode({
            'cards': [
              for (var i = 0; i < 8; i++) {'front': 'F$i'},
            ],
          }),
        ),
        _throwsAi,
      );
    });
  });

  group('summary', () {
    test('valid JSON gives one bullet per line', () {
      final summary = StudyAiParser.summary(
        jsonEncode({
          'bullets': ['One.', 'Two\nlines.', 'Three.'],
        }),
      );

      expect(summary, 'One.\nTwo lines.\nThree.');
    });

    test('2 bullets throws AiFailure', () {
      expect(
        () => StudyAiParser.summary(
          jsonEncode({
            'bullets': ['One.', 'Two.'],
          }),
        ),
        _throwsAi,
      );
    });

    test('7 bullets throws AiFailure', () {
      expect(
        () => StudyAiParser.summary(
          jsonEncode({'bullets': List.filled(7, 'Point.')}),
        ),
        _throwsAi,
      );
    });

    test('a JSON array instead of an object throws AiFailure', () {
      expect(() => StudyAiParser.summary('["One", "Two", "Three"]'), _throwsAi);
    });
  });
}
