import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/notes/domain/validation/note_rules.dart';

void main() {
  group('title', () {
    test('accepts 1 to 80 characters after trimming', () {
      expect(NoteRules.title(' T '), isNull);
      expect(NoteRules.title('a' * 80), isNull);
    });

    test('rejects a blank title', () {
      expect(NoteRules.title('   '), 'Title is required');
    });

    test('rejects more than 80 characters', () {
      expect(NoteRules.title('a' * 81), isNotNull);
    });
  });

  group('content', () {
    test('accepts empty content and up to 20 000 characters', () {
      expect(NoteRules.content(''), isNull);
      expect(NoteRules.content('a' * 20000), isNull);
    });

    test('rejects more than 20 000 characters', () {
      expect(NoteRules.content('a' * 20001), isNotNull);
    });
  });
}
