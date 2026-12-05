import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/entities/note.dart';
import 'package:studdybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/summary_state.dart';

import '../../helpers.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late MockSummarizeNote summarizeNote;
  final now = DateTime(2026, 12, 5, 9);

  setUpAll(() => registerFallbackValue(tLongNote));
  setUp(() => summarizeNote = MockSummarizeNote());

  SummaryCubit build() => SummaryCubit(summarizeNote, now: () => now);

  group('generate', () {
    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, success] with the new summary',
      setUp: () => when(
        () => summarizeNote(tLongNote),
      ).thenAnswer((_) async => tSummary),
      build: build,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.success,
          summary: tSummary,
          generatedAt: now,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, failure] when AI fails',
      setUp: () => when(
        () => summarizeNote(any()),
      ).thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
      build: build,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => const [
        SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    final saved = SummaryState(
      status: SummaryStatus.success,
      summary: tSummary,
      generatedAt: DateTime(2026, 12, 1),
      isStale: true,
    );

    blocTest<SummaryCubit, SummaryState>(
      'a failed Regenerate keeps the previous summary and date, plus the error',
      setUp: () => when(
        () => summarizeNote(any()),
      ).thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
      build: build,
      seed: () => saved,
      act: (cubit) => cubit.generate(tLongNote),
      expect: () => [
        SummaryState(
          status: SummaryStatus.loading,
          summary: tSummary,
          generatedAt: DateTime(2026, 12, 1),
          isStale: true,
        ),
        SummaryState(
          status: SummaryStatus.failure,
          summary: tSummary,
          generatedAt: DateTime(2026, 12, 1),
          isStale: true,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'a successful Regenerate replaces the summary and clears the stale flag',
      setUp: () => when(
        () => summarizeNote(tLongNote),
      ).thenAnswer((_) async => 'New point'),
      build: build,
      seed: () => saved,
      act: (cubit) => cubit.generate(tLongNote),
      skip: 1,
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: 'New point',
          generatedAt: now,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'emits nothing after close',
      setUp: () => when(() => summarizeNote(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return tSummary;
      }),
      build: build,
      act: (cubit) {
        cubit.generate(tLongNote);
        return cubit.close();
      },
      wait: const Duration(milliseconds: 20),
      expect: () => const [SummaryState(status: SummaryStatus.loading)],
    );
  });

  group('showSaved', () {
    final summaryAt = DateTime(2026, 12, 1);

    blocTest<SummaryCubit, SummaryState>(
      'shows the saved summary with its date',
      build: build,
      act: (cubit) => cubit.showSaved(
        Note(
          id: 'n1',
          subjectId: 's1',
          title: 'T',
          content: 'C',
          summary: tSummary,
          summaryUpdatedAt: summaryAt,
          updatedAt: DateTime(2026, 11, 30),
        ),
      ),
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: tSummary,
          generatedAt: summaryAt,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'flags a summary older than the last edit as stale',
      build: build,
      act: (cubit) => cubit.showSaved(
        Note(
          id: 'n1',
          subjectId: 's1',
          title: 'T',
          content: 'C',
          summary: tSummary,
          summaryUpdatedAt: summaryAt,
          updatedAt: DateTime(2026, 12, 2),
        ),
      ),
      expect: () => [
        SummaryState(
          status: SummaryStatus.success,
          summary: tSummary,
          generatedAt: summaryAt,
          isStale: true,
        ),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'stays idle when the note has no summary',
      build: build,
      act: (cubit) => cubit.showSaved(tLongNote),
      expect: () => const <SummaryState>[],
    );
  });

  test('bullets splits the summary into lines', () {
    const state = SummaryState(summary: 'One\n\n Two \nThree');
    expect(state.bullets, ['One', 'Two', 'Three']);
  });
}
