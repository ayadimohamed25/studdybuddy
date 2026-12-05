import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';

import '../../helpers.dart';

void main() {
  late MockStudyAiRepository ai;
  late GenerateFlashcards generateFlashcards;

  setUpAll(() => registerFallbackValue(tLongNote));

  setUp(() {
    ai = MockStudyAiRepository();
    generateFlashcards = GenerateFlashcards(ai);
  });

  test('returns the cards from the repository', () async {
    when(
      () => ai.generateFlashcards(tLongNote),
    ).thenAnswer((_) async => tFlashcards);

    expect(await generateFlashcards(tLongNote), tFlashcards);
  });

  test('rethrows AiFailure', () {
    when(
      () => ai.generateFlashcards(any()),
    ).thenThrow(const AiFailure('AI error'));

    expect(() => generateFlashcards(tLongNote), throwsA(isA<AiFailure>()));
  });

  test('throws ValidationFailure for a short note, no AI call', () {
    expect(
      () => generateFlashcards(tShortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => ai.generateFlashcards(any()));
  });
}
