import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/notes/domain/entities/note.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studdybuddy/features/study_tools/presentation/widgets/study_hub_view.dart';

import '../../helpers.dart';

class MockStudyHubCubit extends MockCubit<StudyHubState>
    implements StudyHubCubit {}

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  late MockStudyHubCubit hub;
  late MockSummaryCubit summary;
  late MockQuizCubit quiz;
  late MockFlashcardsCubit flashcards;

  setUpAll(() => registerFallbackValue(tLongNote));

  setUp(() {
    hub = MockStudyHubCubit();
    summary = MockSummaryCubit();
    quiz = MockQuizCubit();
    flashcards = MockFlashcardsCubit();
    when(() => summary.state).thenReturn(const SummaryState());
    when(() => quiz.state).thenReturn(const QuizState());
    when(() => flashcards.state).thenReturn(const FlashcardsState());
  });

  void showNote(Note note) => when(
    () => hub.state,
  ).thenReturn(StudyHubState(status: StudyHubStatus.success, note: note));

  Future<void> pumpView(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<StudyHubCubit>.value(value: hub),
            BlocProvider<SummaryCubit>.value(value: summary),
            BlocProvider<QuizCubit>.value(value: quiz),
            BlocProvider<FlashcardsCubit>.value(value: flashcards),
          ],
          child: const StudyHubView(subjectId: 's1', noteId: 'n1'),
        ),
      ),
    );
  }

  group('hub', () {
    testWidgets('shows a progress indicator while the note loads', (
      tester,
    ) async {
      when(() => hub.state).thenReturn(const StudyHubState());

      await pumpView(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('a load error shows the message and Retry', (tester) async {
      when(() => hub.state).thenReturn(
        const StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: 'This note was deleted',
        ),
      );

      when(
        () => hub.load(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      ).thenAnswer((_) async {});

      await pumpView(tester);
      await tester.tap(find.text('Retry'));

      expect(find.text('This note was deleted'), findsOneWidget);
      verify(() => hub.load(subjectId: 's1', noteId: 'n1')).called(1);
    });

    testWidgets('shows the note title and 3 tabs, nothing generated (AC1)', (
      tester,
    ) async {
      showNote(tLongNote);

      await pumpView(tester);

      expect(find.text('Limits'), findsOneWidget);
      expect(find.text('Summary'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('Generate summary'), findsOneWidget);
      verifyNever(() => summary.generate(any()));
      verifyNever(() => quiz.generate(any()));
      verifyNever(() => flashcards.generate(any()));
    });

    testWidgets('shows a saved summary when the note loads (AC4)', (
      tester,
    ) async {
      whenListen(
        hub,
        Stream.value(
          StudyHubState(status: StudyHubStatus.success, note: tLongNote),
        ),
        initialState: const StudyHubState(),
      );

      await pumpView(tester);
      await tester.pump();

      verify(() => summary.showSaved(tLongNote)).called(1);
    });
  });

  group('summary tab', () {
    testWidgets('a short note disables Generate with the hint (AC2)', (
      tester,
    ) async {
      showNote(tShortNote);

      await pumpView(tester);

      expect(
        find.text('Write at least 200 characters to use AI tools'),
        findsOneWidget,
      );
      final button = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Generate summary'),
          matching: find.byWidgetPredicate((w) => w is FilledButton),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('Generate summary calls the Cubit (AC3)', (tester) async {
      showNote(tLongNote);
      when(() => summary.generate(any())).thenAnswer((_) async {});

      await pumpView(tester);
      await tester.tap(find.text('Generate summary'));

      verify(() => summary.generate(tLongNote)).called(1);
    });

    testWidgets('loading shows "Generating summary…" (AC3)', (tester) async {
      showNote(tLongNote);
      when(
        () => summary.state,
      ).thenReturn(const SummaryState(status: SummaryStatus.loading));

      await pumpView(tester);

      expect(find.text('Generating summary…'), findsOneWidget);
    });

    testWidgets('an error shows the message and Retry (AC11)', (tester) async {
      showNote(tLongNote);
      when(() => summary.state).thenReturn(
        const SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
      when(() => summary.generate(any())).thenAnswer((_) async {});

      await pumpView(tester);
      await tester.tap(find.text('Retry'));

      expect(
        find.text("AI couldn't generate this. Try again."),
        findsOneWidget,
      );
      verify(() => summary.generate(tLongNote)).called(1);
    });

    testWidgets('a failed Regenerate keeps the summary and shows the error '
        'with Retry next to it (AC4, AC11)', (tester) async {
      showNote(tLongNote);
      when(() => summary.state).thenReturn(
        SummaryState(
          status: SummaryStatus.failure,
          summary: 'First point\nSecond point\nThird point',
          generatedAt: DateTime(2026, 12, 1),
          errorMessage: 'AI is busy right now. Try again later.',
        ),
      );
      when(() => summary.generate(any())).thenAnswer((_) async {});

      await pumpView(tester);

      expect(find.text('First point'), findsOneWidget);
      expect(find.textContaining('Generated'), findsOneWidget);
      expect(
        find.text('AI is busy right now. Try again later.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Retry'));
      verify(() => summary.generate(tLongNote)).called(1);
    });

    testWidgets('a summary shows bullets, date, Regenerate and the banner '
        '(AC4, AC5)', (tester) async {
      showNote(tLongNote);
      when(() => summary.state).thenReturn(
        SummaryState(
          status: SummaryStatus.success,
          summary: 'First point\nSecond point\nThird point',
          generatedAt: DateTime(2026, 12, 1),
          isStale: true,
        ),
      );

      await pumpView(tester);

      expect(find.text('First point'), findsOneWidget);
      expect(find.text('Third point'), findsOneWidget);
      expect(find.textContaining('Generated'), findsOneWidget);
      expect(find.text('Regenerate'), findsOneWidget);
      expect(find.text('Your note changed since this summary'), findsOneWidget);
    });
  });

  group('quiz tab', () {
    Future<void> openQuiz(WidgetTester tester) async {
      await pumpView(tester);
      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
    }

    testWidgets('an answered question shows right/wrong and the explanation '
        '(AC7)', (tester) async {
      showNote(tLongNote);
      // Question 1: the correct option is A (index 0); D was picked.
      when(() => quiz.state).thenReturn(
        QuizState(
          status: QuizStatus.inProgress,
          questions: tQuiz,
          answers: const [3],
        ),
      );

      await openQuiz(tester);

      expect(find.text('1 / 5'), findsOneWidget);
      expect(find.text('Your answer'), findsOneWidget);
      expect(find.text('Correct answer'), findsOneWidget);
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('Because 1.'), findsOneWidget);
      expect(find.text('Next question'), findsOneWidget);
    });

    testWidgets('tapping an option answers it', (tester) async {
      showNote(tLongNote);
      when(
        () => quiz.state,
      ).thenReturn(QuizState(status: QuizStatus.inProgress, questions: tQuiz));

      await openQuiz(tester);
      await tester.tap(find.text('Beta'));

      verify(() => quiz.answer(1)).called(1);
    });

    testWidgets('the score screen shows x/5, Retry same quiz and New quiz '
        '(AC8)', (tester) async {
      showNote(tLongNote);
      when(() => quiz.state).thenReturn(
        QuizState(
          status: QuizStatus.finished,
          questions: tQuiz,
          currentIndex: 4,
          answers: const [0, 1, 0, 3, 3],
        ),
      );

      await openQuiz(tester);

      expect(find.text('3/5'), findsOneWidget);
      expect(find.text('Retry same quiz'), findsOneWidget);
      expect(find.text('New quiz'), findsOneWidget);
    });
  });

  group('flashcards tab', () {
    testWidgets('shows the counter and flips on tap (AC10)', (tester) async {
      showNote(tLongNote);
      when(() => flashcards.state).thenReturn(
        FlashcardsState(
          status: FlashcardsStatus.success,
          cards: tFlashcards,
          index: 2,
        ),
      );

      await pumpView(tester);
      await tester.tap(find.text('Flashcards'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Front 3'));

      expect(find.text('3 / 8'), findsOneWidget);
      verify(() => flashcards.flip()).called(1);
    });
  });
}
