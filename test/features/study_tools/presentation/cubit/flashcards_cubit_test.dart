import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

import '../../helpers.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  late MockGenerateFlashcards generateFlashcards;

  setUpAll(() => registerFallbackValue(tLongNote));
  setUp(() => generateFlashcards = MockGenerateFlashcards());

  FlashcardsCubit build() => FlashcardsCubit(generateFlashcards);

  final deck = FlashcardsState(
    status: FlashcardsStatus.success,
    cards: tFlashcards,
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, success] with 8 cards',
    setUp: () => when(
      () => generateFlashcards(tLongNote),
    ).thenAnswer((_) async => tFlashcards),
    build: build,
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      deck,
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, failure] when AI fails',
    setUp: () => when(
      () => generateFlashcards(any()),
    ).thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
    build: build,
    act: (cubit) => cubit.generate(tLongNote),
    expect: () => const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'flip turns the card over and back',
    build: build,
    seed: () => deck,
    act: (cubit) => cubit
      ..flip()
      ..flip(),
    expect: () => [deck.copyWith(isFlipped: true), deck],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'next shows the next card front side up',
    build: build,
    seed: () => deck.copyWith(isFlipped: true),
    act: (cubit) => cubit.next(),
    expect: () => [deck.copyWith(index: 1)],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'next does nothing on the last card',
    build: build,
    seed: () => deck.copyWith(index: 7),
    act: (cubit) => cubit.next(),
    expect: () => const <FlashcardsState>[],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'previous does nothing on the first card',
    build: build,
    seed: () => deck,
    act: (cubit) => cubit.previous(),
    expect: () => const <FlashcardsState>[],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'previous shows the previous card',
    build: build,
    seed: () => deck.copyWith(index: 3),
    act: (cubit) => cubit.previous(),
    expect: () => [deck.copyWith(index: 2)],
  );
}
