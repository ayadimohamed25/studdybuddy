import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/subjects/data/models/subject_model.dart';

void main() {
  test('an existing subject keeps its stored color, even a retired one', () {
    const retiredBlue = 0xFF2563EB;

    final subject = SubjectModel.fromMap('s1', {
      'name': 'Algebra',
      'colorValue': retiredBlue,
    }).toEntity();

    expect(subject.colorValue, retiredBlue);
  });
}
