import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/study_tools/data/study_prompts.dart';

void main() {
  const title = 'Limits';
  const content = 'A limit describes the value a function approaches.';

  final builders = {
    'summary': StudyPrompts.summary,
    'quiz': StudyPrompts.quiz,
    'flashcards': StudyPrompts.flashcards,
  };

  for (final entry in builders.entries) {
    test('${entry.key} prompt contains the title and content', () {
      final prompt = entry.value(title: title, content: content);

      expect(prompt, contains('Title: $title'));
      expect(prompt, contains(content));
    });

    test('${entry.key} prompt asks for the note language', () {
      final prompt = entry.value(title: title, content: content);

      expect(prompt, contains('same language as the note'));
    });
  }

  test('content is capped at 20 000 characters', () {
    final prompt = StudyPrompts.quiz(title: title, content: 'a' * 20005);

    expect(prompt, contains('a' * 20000));
    expect(prompt, isNot(contains('a' * 20001)));
  });
}
