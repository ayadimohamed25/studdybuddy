import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

import '../../helpers.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late MockGenerateQuiz generateQuiz;

  setUpAll(() => registerFallbackValue(tLongNote));
  setUp(() => generateQuiz = MockGenerateQuiz());

  QuizCubit build() => QuizCubit(generateQuiz);

  // In tQuiz, question i has correctIndex i % 4.
  final started = QuizState(status: QuizStatus.inProgress, questions: tQuiz);

  group('generate', () {
    blocTest<QuizCubit, QuizState>(
      'emits [loading, inProgress] with 5 questions',
      setUp: () =>
          when(() => generateQuiz(tLongNote)).thenAnswer((_) async => tQuiz),
      build: build,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => [const QuizState(status: QuizStatus.loading), started],
    );

    blocTest<QuizCubit, QuizState>(
      'emits [loading, failure] when AI fails',
      setUp: () => when(
        () => generateQuiz(any()),
      ).thenThrow(const AiFailure('AI is busy right now. Try again later.')),
      build: build,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => const [
        QuizState(status: QuizStatus.loading),
        QuizState(
          status: QuizStatus.failure,
          errorMessage: 'AI is busy right now. Try again later.',
        ),
      ],
    );
  });

  group('answer', () {
    blocTest<QuizCubit, QuizState>(
      'a right answer is recorded and scores 1',
      build: build,
      seed: () => started,
      act: (cubit) => cubit.answer(0),
      verify: (cubit) {
        expect(cubit.state.currentAnswer, 0);
        expect(cubit.state.isAnswerCorrect(0), isTrue);
        expect(cubit.state.score, 1);
      },
    );

    blocTest<QuizCubit, QuizState>(
      'a wrong answer is recorded and scores 0',
      build: build,
      seed: () => started,
      act: (cubit) => cubit.answer(3),
      verify: (cubit) {
        expect(cubit.state.currentAnswer, 3);
        expect(cubit.state.isAnswerCorrect(0), isFalse);
        expect(cubit.state.score, 0);
      },
    );

    blocTest<QuizCubit, QuizState>(
      'a second answer to the same question is ignored',
      build: build,
      seed: () => started,
      act: (cubit) => cubit
        ..answer(3)
        ..answer(0),
      expect: () => [
        started.copyWith(answers: [3]),
      ],
    );
  });

  group('next', () {
    blocTest<QuizCubit, QuizState>(
      'does nothing before the question is answered',
      build: build,
      seed: () => started,
      act: (cubit) => cubit.next(),
      expect: () => const <QuizState>[],
    );

    blocTest<QuizCubit, QuizState>(
      'moves to the next question after an answer',
      build: build,
      seed: () => started,
      act: (cubit) => cubit
        ..answer(0)
        ..next(),
      verify: (cubit) => expect(cubit.state.currentIndex, 1),
    );

    blocTest<QuizCubit, QuizState>(
      'finishes with the final score after question 5 (3/5)',
      build: build,
      seed: () => started,
      act: (cubit) {
        // Right, right, wrong, right, wrong.
        for (final option in [0, 1, 0, 3, 3]) {
          cubit
            ..answer(option)
            ..next();
        }
      },
      verify: (cubit) {
        expect(cubit.state.status, QuizStatus.finished);
        expect(cubit.state.score, 3);
      },
    );
  });

  blocTest<QuizCubit, QuizState>(
    'retry keeps the questions and clears the answers',
    build: build,
    seed: () => QuizState(
      status: QuizStatus.finished,
      questions: tQuiz,
      currentIndex: 4,
      answers: const [0, 1, 2, 3, 0],
    ),
    act: (cubit) => cubit.retry(),
    expect: () => [started],
  );
}
