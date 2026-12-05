import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/notes/domain/entities/note.dart';
import 'package:studdybuddy/features/study_tools/domain/validation/study_rules.dart';

Note _note(String content) =>
    Note(id: 'n', subjectId: 's', title: 'T', content: content);

void main() {
  test('a note of 200 characters can use AI', () {
    expect(StudyRules.canUseAi(_note('a' * 200)), isTrue);
  });

  test('a note of 199 characters cannot use AI', () {
    expect(StudyRules.canUseAi(_note('a' * 199)), isFalse);
  });

  test('surrounding whitespace does not count', () {
    expect(StudyRules.canUseAi(_note('  ${'a' * 199}  ')), isFalse);
  });

  test('the hint matches the spec', () {
    expect(
      StudyRules.tooShortMessage,
      'Write at least 200 characters to use AI tools',
    );
  });
}
