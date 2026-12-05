import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studdybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';

import '../../helpers.dart';

class MockGetNote extends Mock implements GetNote {}

void main() {
  late MockGetNote getNote;

  setUp(() => getNote = MockGetNote());

  blocTest<StudyHubCubit, StudyHubState>(
    'emits [loading, success] with the note',
    setUp: () => when(
      () => getNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async => tLongNote),
    build: () => StudyHubCubit(getNote),
    act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      const StudyHubState(),
      StudyHubState(status: StudyHubStatus.success, note: tLongNote),
    ],
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'emits [loading, failure] when the note cannot load',
    setUp: () => when(
      () => getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted')),
    build: () => StudyHubCubit(getNote),
    act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      StudyHubState(),
      StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'This note was deleted',
      ),
    ],
  );
}
