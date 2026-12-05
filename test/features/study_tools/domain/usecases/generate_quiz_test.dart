import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/study_tools/domain/usecases/generate_quiz.dart';

import '../../helpers.dart';

void main() {
  late MockStudyAiRepository ai;
  late GenerateQuiz generateQuiz;

  setUpAll(() => registerFallbackValue(tLongNote));

  setUp(() {
    ai = MockStudyAiRepository();
    generateQuiz = GenerateQuiz(ai);
  });

  test('returns the questions from the repository', () async {
    when(() => ai.generateQuiz(tLongNote)).thenAnswer((_) async => tQuiz);

    expect(await generateQuiz(tLongNote), tQuiz);
  });

  test('rethrows AiFailure', () {
    when(() => ai.generateQuiz(any())).thenThrow(const AiFailure('AI error'));

    expect(() => generateQuiz(tLongNote), throwsA(isA<AiFailure>()));
  });

  test('throws ValidationFailure for a short note, no AI call', () {
    expect(() => generateQuiz(tShortNote), throwsA(isA<ValidationFailure>()));
    verifyNever(() => ai.generateQuiz(any()));
  });
}
