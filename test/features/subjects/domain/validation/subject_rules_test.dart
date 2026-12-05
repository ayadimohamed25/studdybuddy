import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/subjects/domain/validation/subject_rules.dart';

void main() {
  group('name', () {
    test('accepts 1 to 40 characters after trimming', () {
      expect(SubjectRules.name(' A '), isNull);
      expect(SubjectRules.name('a' * 40), isNull);
    });

    test('rejects an empty or blank name', () {
      expect(SubjectRules.name('   '), 'Name is required');
    });

    test('rejects more than 40 characters', () {
      expect(SubjectRules.name('a' * 41), isNotNull);
    });
  });

  group('color', () {
    test('has a fixed palette of 8 colors', () {
      expect(SubjectRules.palette, hasLength(8));
    });

    test('the palette is the DESIGN.md subject accents', () {
      expect(SubjectRules.palette, const [
        0xFF2D8A61, // Sage
        0xFFD96B43, // Terracotta
        0xFF486581, // Periwinkle
        0xFFC07D1E, // Mustard
        0xFF0D8075, // Teal
        0xFF8B5A8C, // Plum
        0xFFB5526A, // Rose
        0xFF5B5FA8, // Indigo
      ]);
    });

    test('a retired color cannot be picked for a new subject', () {
      expect(SubjectRules.color(0xFF2563EB), isNotNull); // old Blue
    });

    test('accepts a palette color', () {
      expect(SubjectRules.color(SubjectRules.palette.last), isNull);
    });

    test('rejects a color outside the palette', () {
      expect(SubjectRules.color(0xFF000000), isNotNull);
    });
  });
}
