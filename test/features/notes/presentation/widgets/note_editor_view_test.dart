import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studdybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studdybuddy/features/notes/presentation/widgets/note_editor_view.dart';

class MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

void main() {
  late MockNoteEditorCubit cubit;

  setUp(() => cubit = MockNoteEditorCubit());

  Future<void> pumpView(WidgetTester tester, {String? noteId}) =>
      tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<NoteEditorCubit>.value(
            value: cubit,
            child: NoteEditorView(subjectId: 's1', noteId: noteId),
          ),
        ),
      );

  testWidgets('shows a progress indicator while the note loads', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(status: NoteEditorStatus.loading, isNew: false),
    );

    await pumpView(tester, noteId: 'n1');

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('a load error shows the message and a retry button', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.loadFailure,
        isNew: false,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pumpView(tester, noteId: 'n1');

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('a failed save shows the error in a snackbar', (tester) async {
    whenListen(
      cubit,
      Stream.value(
        const NoteEditorState(
          status: NoteEditorStatus.actionFailure,
          title: 'Limits',
          errorMessage: 'You are signed out. Sign in again.',
        ),
      ),
      initialState: const NoteEditorState(
        status: NoteEditorStatus.ready,
        title: 'Limits',
      ),
    );

    await pumpView(tester);
    await tester.pump();

    expect(find.text('You are signed out. Sign in again.'), findsOneWidget);
  });

  testWidgets('a new note shows Save but not Study or Delete (AC12, AC13)', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(const NoteEditorState(status: NoteEditorStatus.ready));

    await pumpView(tester);

    expect(find.text('Save'), findsOneWidget);
    expect(find.byTooltip('Study'), findsNothing);
    expect(find.byTooltip('Delete note'), findsNothing);
  });

  testWidgets('an existing note shows Study and Delete (AC12, AC13)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(status: NoteEditorStatus.ready, isNew: false),
    );

    await pumpView(tester, noteId: 'n1');

    expect(find.byTooltip('Study'), findsOneWidget);
    expect(find.byTooltip('Delete note'), findsOneWidget);
  });

  testWidgets('a saved note has Study enabled and no save hint', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(status: NoteEditorStatus.ready, isNew: false),
    );

    await pumpView(tester, noteId: 'n1');

    final study = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.auto_awesome_outlined),
    );
    expect(study.onPressed, isNotNull);
    expect(find.text('Save your changes to use Study'), findsNothing);
  });

  testWidgets('unsaved changes disable Study and show a hint to save first', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.ready,
        isNew: false,
        title: 'Limits (edited)',
        originalTitle: 'Limits',
      ),
    );

    await pumpView(tester, noteId: 'n1');

    final study = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.auto_awesome_outlined),
    );
    expect(study.onPressed, isNull);
    expect(find.text('Save your changes to use Study'), findsOneWidget);
  });

  testWidgets('a title error shows under the title field (AC9)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.ready,
        titleError: 'Title is required',
      ),
    );

    await pumpView(tester);

    expect(find.text('Title is required'), findsOneWidget);
    expect(find.text('0/20000'), findsOneWidget);
  });
}
