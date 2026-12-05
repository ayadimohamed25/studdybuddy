import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/notes/domain/entities/note.dart';

Note _note({String? summary, DateTime? summaryAt, DateTime? editedAt}) => Note(
  id: 'n',
  subjectId: 's',
  title: 'T',
  content: 'C',
  summary: summary,
  summaryUpdatedAt: summaryAt,
  updatedAt: editedAt,
);

void main() {
  final day1 = DateTime(2026, 12, 1);
  final day2 = DateTime(2026, 12, 2);

  test('summary is stale when the note was edited after it', () {
    expect(
      _note(summary: 'S', summaryAt: day1, editedAt: day2).hasStaleSummary,
      isTrue,
    );
  });

  test('summary is fresh when generated after the last edit', () {
    expect(
      _note(summary: 'S', summaryAt: day2, editedAt: day1).hasStaleSummary,
      isFalse,
    );
  });

  test('no summary is never stale', () {
    expect(_note(editedAt: day2).hasStaleSummary, isFalse);
  });

  test('unknown dates are not stale', () {
    expect(_note(summary: 'S', editedAt: day2).hasStaleSummary, isFalse);
  });
}
