import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/notes/data/models/note_model.dart';

void main() {
  test('fromMap reads summary and summaryUpdatedAt', () {
    final summaryAt = DateTime(2026, 12, 1, 10);
    final editedAt = DateTime(2026, 12, 2, 9);

    final note = NoteModel.fromMap('n1', 's1', {
      'title': 'Limits',
      'content': 'Body',
      'summary': 'One\nTwo\nThree',
      'summaryUpdatedAt': Timestamp.fromDate(summaryAt),
      'updatedAt': Timestamp.fromDate(editedAt),
    }).toEntity();

    expect(note.summary, 'One\nTwo\nThree');
    expect(note.summaryUpdatedAt, summaryAt);
    expect(note.updatedAt, editedAt);
  });

  test('summaryMap writes summary and its time, never updatedAt', () {
    final map = NoteModel.summaryMap('One\nTwo\nThree');

    expect(map['summary'], 'One\nTwo\nThree');
    expect(map['summaryUpdatedAt'], isA<FieldValue>());
    expect(map.containsKey('updatedAt'), isFalse);
  });
}
