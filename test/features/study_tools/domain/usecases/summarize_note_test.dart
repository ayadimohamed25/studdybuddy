import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/study_tools/domain/usecases/summarize_note.dart';

import '../../../notes/helpers.dart';
import '../../helpers.dart';

void main() {
  late MockStudyAiRepository ai;
  late MockNotesRepository notes;
  late SummarizeNote summarizeNote;

  setUpAll(() => registerFallbackValue(tLongNote));

  setUp(() {
    ai = MockStudyAiRepository();
    notes = MockNotesRepository();
    summarizeNote = SummarizeNote(ai, notes);
  });

  void stubSave() => when(
    () => notes.updateSummary(
      noteId: any(named: 'noteId'),
      subjectId: any(named: 'subjectId'),
      summary: any(named: 'summary'),
    ),
  ).thenAnswer((_) async {});

  test('returns the summary and saves it on the note', () async {
    when(() => ai.summarize(tLongNote)).thenAnswer((_) async => tSummary);
    stubSave();

    final result = await summarizeNote(tLongNote);

    expect(result, tSummary);
    verify(
      () =>
          notes.updateSummary(noteId: 'n1', subjectId: 's1', summary: tSummary),
    ).called(1);
  });

  test('rethrows AiFailure and saves nothing', () async {
    when(() => ai.summarize(any())).thenThrow(const AiFailure('AI error'));

    await expectLater(summarizeNote(tLongNote), throwsA(isA<AiFailure>()));
    verifyNever(
      () => notes.updateSummary(
        noteId: any(named: 'noteId'),
        subjectId: any(named: 'subjectId'),
        summary: any(named: 'summary'),
      ),
    );
  });

  test('rethrows the Failure when saving the summary fails', () async {
    when(() => ai.summarize(tLongNote)).thenAnswer((_) async => tSummary);
    when(
      () => notes.updateSummary(
        noteId: any(named: 'noteId'),
        subjectId: any(named: 'subjectId'),
        summary: any(named: 'summary'),
      ),
    ).thenThrow(const AuthFailure('You are signed out. Sign in again.'));

    await expectLater(summarizeNote(tLongNote), throwsA(isA<AuthFailure>()));
  });

  test('throws ValidationFailure for a short note, no AI call', () async {
    await expectLater(
      summarizeNote(tShortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => ai.summarize(any()));
  });
}
